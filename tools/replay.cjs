// Run Apple2TS's Enhanced IIe CPU, ROM and Disk II implementation in process.
// Usage: node tools/replay.cjs MODE SIDE1.woz SIDE2.woz OUTPUT
const fs = require('node:fs')
const path = require('node:path')
const crypto = require('node:crypto')
const zlib = require('node:zlib')
const { execFileSync } = require('node:child_process')
const [mode, side1, side2, output] = process.argv.slice(2)
if (!['route', 'probe', 'journey', 'tomb', 'hunt', 'side2', 'hello', 'ram-error', 'rom-error', 'disk-error', 'management', 'atlas', 'map'].includes(mode) || !output) throw Error('Expected mode, two images and output directory')
const root = path.resolve(process.env.APPLE2TS || '../apple2ts')
const ts = require(path.join(root, 'node_modules/typescript'))
require.extensions['.ts'] = (mod, file) => mod._compile(ts.transpile(fs.readFileSync(file, 'utf8'), {
  target: ts.ScriptTarget.ES2021, module: ts.ModuleKind.CommonJS, esModuleInterop: true,
}), file)
const worker = name => require(path.join(root, 'src/worker', name + '.ts'))
const board = worker('motherboard')
const { memory, getTextPageAsString } = worker('memory')
const { s6502: cpu } = worker('instructions')
const { processInstruction } = worker('cpu6502')
const { setKeyboardState } = worker('devices/keyboard')
const { doSetEmuDriveNewData, getDriveDataByIndex } = worker('devices/drivestate')
const digest = data => crypto.createHash('sha256').update(data).digest('hex')
const disks = [side1, side2].map(file => fs.readFileSync(file))
fs.mkdirSync(output, { recursive: true })
worker('worker2main').setIsTesting()
board.doSetMachineName('APPLE2EE', false, false)
board.doSetAppMode('game')
const commitFile = path.join(output, 'emulator-version.txt')
const fd = fs.openSync(commitFile, 'w')
try {
  execFileSync('git', ['-C', root, 'rev-parse', 'HEAD'], {stdio:['ignore',fd,'inherit']})
} finally {
  fs.closeSync(fd)
}
const report = {
  mode, images: disks.map(digest), apple2ts: fs.readFileSync(commitFile, 'utf8').trim(),
  machine: 'Enhanced Apple IIe, 64 KiB main + 64 KiB auxiliary, slot 6 Disk II, drive 1',
  rom: digest(Buffer.from(worker('roms/rom_2e').romBase64, 'base64')),
  slot6rom: digest(Buffer.from(worker('roms/slot_disk2_cx00').disk2driver)),
  keys: [], checkpoints: {}, loads: [], riverEntries: [], firstNote: null, speakerEdges: [],
}
let mounted
function mount(side) {
  if (mounted) {
    // WOZ track writes modify the mounted buffer. Save the bytes on eject.
    const saved = Buffer.from(getDriveDataByIndex(2))
    if (saved.readUInt32LE(8)) saved.writeUInt32LE(zlib.crc32(saved.subarray(12)), 8)
    disks[mounted-1] = saved
  }
  const accepted = doSetEmuDriveNewData({index:2, hardDrive:false, drive:1,
    filename:'side' + side + '.woz', diskData:Uint8Array.from(disks[side-1]), isWriteProtected:false})
  if (!accepted) throw Error('Drive rejected side ' + side)
  mounted = side
}
function key(ch, line) {
  const code = ch.charCodeAt(0)
  setKeyboardState({key:code, isDown:true})
  setKeyboardState({key:code, isDown:false})
  report.keys.push([cpu.cycleCount, line, ch])
}
function be32(n) {
  const data = Buffer.alloc(4)
  data.writeUInt32BE(n)
  return data
}
function chunk(type, payload) {
  const data = Buffer.concat([Buffer.from(type), payload])
  return Buffer.concat([be32(payload.length), data, be32(zlib.crc32(data))])
}
function capture(name, text) {
  if (report.checkpoints[name]) return
  const switches = board.getSoftSwitches()
  const entry = {side:mounted, pc:cpu.PC, cycles:cpu.cycleCount, text:text.trim()}
  if (!switches.TEXT && switches.HIRES) {
    const base = switches.PAGE2 ? 0x4000 : 0x2000
    const dots = Buffer.alloc(192 * 281)
    const colors = Buffer.alloc(192 * 40)
    for (let y=0; y<192; y++) {
      const row = base + (y%8)*1024 + ((y>>3)%8)*128 + (y>>6)*40
      for (let x=0; x<40; x++) {
        const cell = memory[row+x]
        colors[y*40+x] = cell
        for (let b=0; b<7; b++) dots[y*281+1+x*7+b] = ((cell>>b)&1)*255
      }
    }
    const header = Buffer.concat([be32(280),be32(192),Buffer.from([8,0,0,0,0])])
    fs.writeFileSync(path.join(output, name+'.png'), Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
      chunk('IHDR',header),chunk('IDAT',zlib.deflateSync(dots)),chunk('IEND',Buffer.alloc(0))]))
    entry.hgr = digest(colors)
    entry.page = base
  }
  report.checkpoints[name] = entry
  if (audit && name!=='title') audit.checkpoint(name,mounted)
}
const word = address => memory[address] + 256*memory[address+1]
let lastPrintLine = 0, overlay = '', program = 'MENU', namePrompt = 0
function real(p) {
  if (!memory[p]) return 0
  const f=(memory[p+1]&127)*2**24 + memory[p+2]*65536 + memory[p+3]*256 + memory[p+4]
  return (1+f/2**31)*2**(memory[p]-129)*(memory[p+1]&128 ? -1 : 1)
}
function arrayData(name,strings=false) {
  for (let p=word(0x6b); p<word(0x6d); p+=word(p+2)) {
    if (memory[p]===name.charCodeAt(0) && memory[p+1]===((name.charCodeAt(1)||0)|(strings?128:0)))
      return p+5+2*memory[p+4]
    if (!word(p+2)) break
  }
  throw Error('Missing array '+name)
}
function stringValue(name) {
  for (let p=word(0x69);p<word(0x6b);p+=7) {
    if (memory[p]===name.charCodeAt(0) && memory[p+1]===((name.charCodeAt(1)||0)|128)) {
      const addr=word(p+3)
      return Buffer.from(memory.subarray(addr,addr+memory[p+2])).toString('latin1')
    }
  }
  throw Error('Missing string variable '+name)
}
function numberValue(name) {
  for (let p=word(0x69); p<word(0x6b); p+=7) {
    if (memory[p]!==name.charCodeAt(0) || memory[p+1] !== (name.charCodeAt(1)||0)) continue
    return real(p+2)
  }
  throw Error('Missing numeric variable '+name)
}
const probe = mode==='probe' ? require('./korean_trace.cjs')({board,cpu,memory,word,capture,report,numberValue}) : null
const audit = process.env.KOREAN_REPORT ? require('./korean_runtime.cjs')({
  directory:process.env.KOREAN_REPORT,board,cpu,memory,word,digest,report,
  auxBase:require(path.join(root,'src/common/utility.ts')).RamWorksMemoryStart
}) : null
const journey = mode==='journey' || mode==='tomb'
let atlasBytes=null,atlasIndex=0
let remounted = false
let savedScore = null
const talked = new Set()
let transcript = '', previousLine = -1, index = 0, shop = 0, last = 0
let sawRom = false, finished = false, calledTrailMenu = false
let boot = mode !== 'side2', pendingRiver = null
const direct = {romReads:[], groups:[], rwtsReads:[], transfers:[]}
const stages = new Set([0x081a, 0x087a, 0x099c, 0x7400, 0x3000, 0x6000])
function hardwareScreen() {
  return getTextPageAsString().replace(/(.{40})/g, '$1\n').split('\n').map(s=>s.trimEnd()).join('\n').trim()
}
const hardware = ['hello','ram-error','rom-error','disk-error'].includes(mode)
function traceBoot(pc) {
  if (stages.delete(pc)) direct.transfers.push(pc)
  if (pc===0x0847) direct.romReads.push([memory[0x3d], memory[0x27]*256])
  if (pc===0x0b97 || pc===0x315c)
    direct.groups.push([pc, cpu.Accum, cpu.YReg, memory[0x40], word(0x3e)])
  if (pc===0xbd00) {
    const iob = cpu.Accum*256+cpu.YReg
    direct.rwtsReads.push([memory[iob+4], memory[iob+5], word(iob+8), memory[iob+12]])
  }
  if (pc===0x6000) {
    boot = false
    report.directBoot = direct
  }
}
function response(line, pc) {
  if (mode==='management' && line===1015) return '\x01'
  if (mode==='map' && line===4060) return '3\r'
  if (journey) {
    if (line===1015 && program==='MENU' && savedScore!==null) return '3\r'
    if (line===500) return namePrompt===6030 ? '\r' : 'Alexanx\bdra\r'
    if (line===4060 && numberValue('LL')===0) {
      if (!talked.has(mounted)) return '8\r'
      if (mounted===1 && !report.checkpoints.trade) return '7\r'
      if (mounted===2 && numberValue('LM')===5 && !report.checkpoints['fort-store']) return '9\r'
    }
    if (line===30120 && lastPrintLine===1006 && numberValue('LM')===5 && !talked.has(2)) return 'Y\r'
    if (overlay==='BUY.LIB' && line===50010) return '8\r'
    if (overlay==='END.LIB' && line===50010) return '1\r'
    if (program==='WIN' && line===530) return 'Korean Trail\r'
    if (program==='OREGON TRAIL' && line===30120 && lastPrintLine===50015 && overlay==='TOMB.LIB') return 'Y\r'
    if (line===50020 && overlay==='TOMB.LIB') return 'Beyond the river\r'
  }
  if (pc === 0x67f1 || line===955 || line===956) return ' '
  if (line===1015) return report.checkpoints.scores ? '1\r' : '3\r'
  if (mode==='hunt' && line===4060 && calledTrailMenu) return '8\r'
  if ([4025,6020,4060,2120].includes(line)) return '1\r'
  if (line===50015) return '2\r'
  if (line===500) return namePrompt===6030 ? '\r' : 'Jo\r'
  if (line===30120) return lastPrintLine===6040 ? 'Y\r' : 'N\r'
  if (line===252) return ['1','2','3','5',' '][shop++]
  if (line===254) return '\r'
  return {405:'9\r',510:'2000\r',610:'20\r',810:'3\r'}[line]
}
mount(mode==='side2' ? 2 : 1)
board.doBoot()
for (let i=0; i<(journey?1300000000:450000000) && !finished; i++) {
  const pc = cpu.PC
  if (hardware) {
    // Use the game's loader to open side 2 HELLO. For errors supply the
    // failed check at its native branch; run the original display code.
    if (mode==='hello' && pc===0x3080 && mounted===1) {
      mount(2)
      memory.set(Buffer.from('HELLO').map(x=>x|128),0x308a)
      cpu.XReg=5
    }
    if (mode==='ram-error' && pc===0x0942) memory[0x03ad]=32
    if (mode==='rom-error' && pc===0x08bb) cpu.PC=0x08cf
    if (mode==='disk-error' && pc===0x0a38) {
      cpu.Accum=0x27
      cpu.PC=0x09c3
    }
    if (mode==='hello' && word(0x75)===30 && !(i%2000)) {
      const screen=hardwareScreen()
      if (screen.includes('PRESS SPACE BAR TO CONTINUE')) {
        capture(mode,screen)
        finished=true
      }
    } else if (pc===0x08ad) {
      capture(mode,hardwareScreen())
      finished=true
    }
    if (i>12000000) throw Error(mode+' at '+cpu.PC.toString(16)+' '+word(0x75)+' '+hardwareScreen())
  } else if (mode==='side2') {
    if (pc===0xc600 && report.checkpoints.prompt) sawRom = true
    if (pc===0x084e) {
      const screen = getTextPageAsString().replace(/(.{40})/g, '$1\n').split('\n').map(s=>s.trimEnd()).join('\n')
      if (!/Please insert side 1/i.test(screen) || !/Press Space Bar/i.test(screen)) throw Error(screen)
      if (sawRom) {
        capture('after-space', screen)
        finished = true
      } else if (!report.checkpoints.prompt) {
        capture('prompt', screen)
        key(' ', null)
      }
    }
    if (i>6000000) throw Error('Side 2 failed to return through its slot ROM')
  } else {
    if (boot) traceBoot(pc)
    const line = word(0x75)
    if (mode==='atlas' && atlasBytes && pc===0x02f0) {
      if (atlasIndex===atlasBytes.length) {
        capture('atlas','')
        finished=true
        break
      }
      memory[0x2f1]=atlasBytes[atlasIndex++]|128
    }
    if (audit) {
      audit.step(pc,line)
      if (pc===0xd7d2 || pc===0x7db7) audit.sample(program,overlay,mounted,pc)
    }
    if (probe) probe.step(pc,line,mounted)
    if (pendingRiver && line===50000) {
      report.riverEntries.push({...pendingRiver, entryLine:line, cycle:cpu.cycleCount})
      if (audit) audit.river(pendingRiver)
      if (probe) probe.river(pendingRiver)
      pendingRiver = null
    }
    if (pc===0x0a67 && !report.checkpoints.title) capture('title', '')
    if (pc===0x6b42) index=0
    if (pc===0x6115) {
      if (line===6015 || line===6030) namePrompt=line
      if (line<30000 || line>=42000) lastPrintLine=line
      const ch = cpu.Accum & 127
      transcript += ch===13 ? '\n' : ch>=32 && ch!==127 ? String.fromCharCode(ch) : ' '
      if (transcript.length>12000) transcript = transcript.slice(-9000)
    }
    if (journey && program==='FLOAT' && pc===0x86d1 && line===1090) {
      if (!report.checkpoints.raft) capture('raft','')
      const dir=numberValue('DI'), hp=numberValue('HP'), tc=numberValue('TC')
      const rocks=[]
      const flags=arrayData('FL'), xs=arrayData('RX'), ys=arrayData('RY')
      for (let r=0;r<2;r++) if (real(flags+5*r)) rocks.push([real(xs+5*r),real(ys+5*r)])
      const memo=new Map()
      // Look ahead using FLOAT's collision rectangles and its one-step steering.
      function cost(h,d,t) {
        if (h===17 && tc+t>205) return -500
        if (h<1 || h>16) return 1000
        const x=84+8*h+6,y=5*h-6+18
        for (const [rx,ry] of rocks) {
          const left=rx+t*8+11,top=ry-t*4+1
          if (x<=left+20 && x+20>=left && y<=top+6 && y+7>=top) return 500-t
        }
        const bias=Math.abs((tc+t>192?16:14)-h)*.05
        if (t===9) return bias
        const id=[h,d,t].join(',')
        if (!memo.has(id)) memo.set(id,bias+Math.min(...[-1,0,1].filter(n=>Math.abs(n-d)<=1).map(n=>cost(h+n,n,t+1))))
        return memo.get(id)
      }
      const possible=[0,-1,1].filter(n=>Math.abs(n-dir)<=1)
      const wanted=possible.sort((a,b)=>cost(hp+a,a,0)-cost(hp+b,b,0))[0]
      if (wanted!==dir) key(wanted>dir?'\x15':'\x08',line)
    }
    if (mode==='hunt' && !calledTrailMenu && line===800 && pc===0x86d1) {
      calledTrailMenu = true
      key('\r', line)
    }
    if (mode==='hunt' && line===50011 && pc===0xe0b3) {
      capture('hunt-field', transcript.slice(-200))
      finished = true
      break
    }
    if (pc===0x7c36 || pc===0x7d34) {
      const ptr = word(0xee)
      if (cpu.XReg>0 && cpu.XReg<=30) {
        const file = Buffer.from(memory.subarray(ptr,ptr+cpu.XReg)).toString('latin1')
        if (/^[A-Z0-9. $]+$/.test(file)) {
          const load = {side:mounted, line, file, target:cpu.Accum*256+cpu.YReg, pc}
          report.loads.push(load)
          if (file==='MENU' && program==='WIN' && savedScore!==null) {
            mount(2)
            fs.writeFileSync(path.join(output,'saved-side1.woz'),disks[0])
            mount(1)
            remounted=true
          }
          if (file.endsWith('.LIB')) overlay=file
          if (['MENU','OREGON TRAIL','BUY SUPPLIES','FLOAT','WIN','MANAGEMENT'].includes(file)) program=file
          if (file==='RIVER.LIB') pendingRiver = load
        }
      }
    }
    if (pc===0x7f2b && line===955 && !report.firstNote)
      report.firstNote = {pitch:cpu.Accum, duration:cpu.YReg, cycle:cpu.cycleCount}
    if (report.firstNote && report.speakerEdges.length<6 && (pc===0x7f71 || pc===0x7f8d))
      report.speakerEdges.push(cpu.cycleCount - report.firstNote.cycle)
    const usrWait = (line===252 || line===254 || line===955 || line===956) && (pc===0x86d1 || pc===0x8b30)
    if ((pc===0x6205 || pc===0x67f1 || usrWait) && i-last>8000) {
      if (audit) audit.input(program,overlay,line,mounted)
      if (mode==='map' && overlay==='MAP.LIB' && line===30000) {
        capture('map','')
        finished=true
        break
      }
      if (mode==='management' && program==='MANAGEMENT' && line===1015) {
        capture('management','')
        finished=true
        break
      }
      if (probe && overlay==='RIVER.LIB' && line===30000 && lastPrintLine===50005) probe.atPrompt()
      const context = transcript.slice(-500)
      if (journey) {
        if (program==='MENU' && line===30120 && lastPrintLine===6040) capture('party-names',context)
        if (program==='BUY SUPPLIES' && line===252 && shop===4) capture('receipt',context)
        if (mode==='tomb' && mounted===2 && line===30000 && overlay==='TOMB.LIB' && lastPrintLine===50040 && !remounted) {
          mount(1)
          fs.writeFileSync(path.join(output,'saved-side2.woz'),disks[1])
          mount(2)
          remounted=true
        }
        if (mode==='tomb' && remounted && line===30000 && lastPrintLine===50105) {
          report.tombstone={name:stringValue('A'),epitaph:stringValue('Z'),slot:numberValue('LN')}
          if (report.tombstone.name!=='Alexandra' || report.tombstone.epitaph!=='Beyond the river' ||
              report.tombstone.slot!==0) throw Error('Tomb readback '+JSON.stringify(report.tombstone))
          capture('tomb-readback',context)
          finished=true
          break
        }
        if (line===30000 && overlay==='TALK.LIB' && lastPrintLine===50010) {
          capture('dialogue-'+mounted,context)
          talked.add(mounted)
        }
        if (overlay==='TRADE.LIB' && lastPrintLine===50002 && line===30000) capture('trade-quantities',context)
        if (overlay==='TRADE.LIB' && lastPrintLine!==50002 && [30120,30000].includes(line)) capture('trade',context)
        if (overlay==='BUY.LIB' && line===50010) capture('fort-store',context)
        if (program==='FLOAT' && line===30000) capture('raft-instructions',context)
        if (program==='WIN' && line===30000 && lastPrintLine===605) capture('ending',context)
        if (program==='WIN' && line===30000 && lastPrintLine===635 && mounted===2) mount(1)
        if (program==='WIN' && line===530 && savedScore===null) savedScore=numberValue('SC')
        if (program==='MENU' && line===30120 && lastPrintLine===2015 && savedScore!==null) {
          if (!remounted || !transcript.includes('Korean Trail') || !transcript.includes(String(savedScore))) throw Error('Missing saved score')
          capture('score-readback',context)
          const hi=arrayData('HI',true)
          const field=n=>{
            const p=hi+n*3,addr=word(p+1)
            return Buffer.from(memory.subarray(addr,addr+memory[p])).toString('latin1')
          }
          const rows=Array.from({length:10},(_,r)=>[field(r),field(10+r),field(20+r)])
          if (!rows.some(([n,s])=>n==='Korean Trail' && Number(s)===savedScore)) throw Error('Reopened score array '+JSON.stringify(rows))
          report.savedRows=rows
          report.savedScore=savedScore
          finished=true
          break
        }
      }
      if (line===1015 && pc===0x6205) capture('menu',context)
      if (line===30120 && program==='MENU' && lastPrintLine===2015) capture('scores',context)
      if (line===30000 && !report.checkpoints.store && program==='BUY SUPPLIES' && lastPrintLine===2000) capture('store',context)
      if (line===955 && !report.checkpoints.departure && program==='OREGON TRAIL') capture('departure',context)
      if (line===30000 && overlay==='FLIP.LIB' && lastPrintLine===50005 && mounted===1) {
        capture('flip',context)
        mount(2)
      }
      if (mounted===2 && line===30120 && lastPrintLine===1006 && numberValue('LM')===5) capture('fort-laramie',context)
      if (mounted===2 && line===30000 && overlay==='RIVER.LIB' && lastPrintLine===50005 && numberValue('LM')===9) {
        report.greenRiver = {width:numberValue('RW'), depth:numberValue('RD'), year:numberValue('AY'),month:numberValue('AM'),day:numberValue('AD'),landmark:numberValue('LM')}
        capture('green-river',context)
        if (mode==='atlas') {
          // A disposable CPU harness requests every reference through the
          // installed COUT hook after both real disks have been loaded.
          const {texts}=JSON.parse(fs.readFileSync(path.join(process.env.KOREAN_REPORT,'messages.json')))
          atlasBytes=texts.flatMap((_,id)=>[12,14+Math.floor(id/62),'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'.charCodeAt(id%62),3,13])
          memory.set([0xa9,0,0x20,0x15,0x61,0x4c,0xf0,0x02],0x2f0)
          cpu.PC=0x2f0
          continue
        }
        if (!journey) { finished = true; break }
      }
      if (previousLine!==line || pc!==0x6205) index=0
      previousLine=line
      // MENU seeds RND from the keyboard polling counter. Time the final
      // Return in the menu to reproduce the same party and trail events.
      if (savedScore===null && line===1015 && index===1 && report.checkpoints.scores && word(0x4e)!==594) {
        processInstruction()
        continue
      }
      const keys=response(line,pc)
      if (process.env.TRACE_KEYS) console.log(program,overlay,mounted,line,lastPrintLine,pc.toString(16),index,JSON.stringify(keys),context.slice(-52).trim())
      if (!keys || report.keys.length>900) throw Error('Unhandled input at '+[program,overlay,mounted,line,lastPrintLine]+' '+context)
      key(keys[Math.min(index++, keys.length-1)],line)
      last=i
    }
    if (i-last>85000000) throw Error('Route stalled at '+pc.toString(16)+' '+line+' '+transcript.slice(-200))
  }
  processInstruction()
}
const shortRuns = {
  map:['menu','map'], management:['menu','management'], hunt:['departure','hunt-field'],
  side2:['prompt','after-space']
}
const required = hardware ? [mode] : shortRuns[mode] ||
  ['title','menu','scores','store','departure','flip','fort-laramie','green-river']
if (journey) {
  required.splice(required.indexOf('green-river'),1)
  required.push('dialogue-1','dialogue-2','trade','fort-store')
  required.push(...(mode==='tomb'?['tomb-readback']:['trade-quantities','raft','ending','score-readback']))
}
if (!finished || required.some(k=>!report.checkpoints[k])) throw Error('Missing checkpoint: '+Object.keys(report.checkpoints))
if (audit) audit.finish()
fs.writeFileSync(path.join(output,'run.json'),JSON.stringify(report,null,2)+'\n')
console.log(mode, disks.map(digest).join(' '), Object.keys(report.checkpoints).join(', '))
process.exit(0)
