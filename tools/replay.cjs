// Run Apple2TS's Enhanced IIe CPU, ROM and Disk II implementation in process.
// Usage: node tools/replay.cjs route|hunt|side2 SIDE1.woz SIDE2.woz OUTPUT
const fs = require('node:fs')
const path = require('node:path')
const crypto = require('node:crypto')
const zlib = require('node:zlib')
const { execFileSync } = require('node:child_process')
const [mode, side1, side2, output] = process.argv.slice(2)
if (!['route', 'hunt', 'side2'].includes(mode) || !output) throw Error('Expected mode, two images and output directory')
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
const { doSetEmuDriveNewData } = worker('devices/drivestate')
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
  // Give the drive a disposable in-memory copy, including on each side change.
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
}
const word = address => memory[address] + 256*memory[address+1]
let transcript = '', previousLine = -1, index = 0, shop = 0, last = 0
let sawRom = false, finished = false, calledTrailMenu = false
let boot = mode !== 'side2', pendingRiver = null
const direct = {romReads:[], groups:[], rwtsReads:[], transfers:[]}
const stages = new Set([0x081a, 0x087a, 0x099c, 0x7400, 0x3000, 0x6000])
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
  if (pc === 0x67f1 || line===955 || line===956) return ' '
  if (line===1015) return report.checkpoints.scores ? '1\r' : '3\r'
  if (mode==='hunt' && line===4060 && calledTrailMenu) return '8\r'
  if ([4025,6020,4060,2120].includes(line)) return '1\r'
  if (line===50015) return '2\r'
  if (line===500) return transcript.includes('other members') ? '\r' : 'Jo\r'
  if (line===30120) return transcript.slice(-200).includes('names correct') ? 'Y\r' : 'N\r'
  if (line===252) return ['1','2','3','5',' '][shop++]
  if (line===254) return '\r'
  return {405:'9\r',510:'2000\r',610:'20\r',810:'3\r'}[line]
}
mount(mode==='side2' ? 2 : 1)
board.doBoot()
for (let i=0; i<450000000 && !finished; i++) {
  const pc = cpu.PC
  if (mode==='side2') {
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
    if (pendingRiver && line===50000) {
      report.riverEntries.push({...pendingRiver, entryLine:line, cycle:cpu.cycleCount})
      pendingRiver = null
    }
    if (pc===0x0a67 && !report.checkpoints.title) capture('title', '')
    if (pc===0x6115) {
      const ch = cpu.Accum & 127
      transcript += ch===13 ? '\n' : ch>=32 && ch!==127 ? String.fromCharCode(ch) : ' '
      if (transcript.length>12000) transcript = transcript.slice(-9000)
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
      const context = transcript.slice(-500)
      if (line===1015 && pc===0x6205) capture('menu',context)
      if (line===30120 && context.includes('how points are earned')) capture('scores',context)
      if (line===30000 && !report.checkpoints.store && context.includes('Before leaving Independence')) capture('store',context)
      if (line===955 && !report.checkpoints.departure && context.includes('Independence')) capture('departure',context)
      if (line===30000 && context.includes('flip the diskette to side 2') && mounted===1) {
        capture('flip',context)
        mount(2)
      }
      if (mounted===2 && line===30120 && context.includes('now at Fort Laramie')) capture('fort-laramie',context)
      if (mounted===2 && line===30000 && context.includes('feet deep in the middle')) {
        capture('green-river',context)
        finished = true
        break
      }
      if (previousLine!==line || pc!==0x6205 || (line===810 && transcript.endsWith('? '))) index=0
      previousLine=line
      // MENU seeds RND from the keyboard polling counter. Time the final
      // Return in the menu to reproduce the same party and trail events.
      if (line===1015 && index===1 && report.checkpoints.scores && word(0x4e)!==594) {
        processInstruction()
        continue
      }
      const keys=response(line,pc)
      if (process.env.TRACE_KEYS) console.log(line, pc.toString(16), index, JSON.stringify(keys), context.slice(-52).trim())
      if (!keys || report.keys.length>900) throw Error('Unhandled input at '+line+' '+context)
      key(keys[Math.min(index++, keys.length-1)],line)
      last=i
    }
    if (i-last>85000000) throw Error('Route stalled at '+pc.toString(16)+' '+line+' '+transcript.slice(-200))
  }
  processInstruction()
}
const required = mode==='hunt' ? ['departure', 'hunt-field'] : mode==='route' ? ['title','menu','scores','store','departure','flip','fort-laramie','green-river'] : ['prompt','after-space']
if (!finished || required.some(k=>!report.checkpoints[k])) throw Error('Missing checkpoint: '+Object.keys(report.checkpoints))
fs.writeFileSync(path.join(output,'run.json'),JSON.stringify(report,null,2)+'\n')
console.log(mode, disks.map(digest).join(' '), Object.keys(report.checkpoints).join(', '))
process.exit(0)
