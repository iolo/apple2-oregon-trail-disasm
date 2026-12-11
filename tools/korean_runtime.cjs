// Observe the production decoder in the 128K machine. The expected Unicode
// strings are independent of the address table and bytes actually read by the CPU.
const fs = require('node:fs')
const path = require('node:path')
module.exports = function runtime({directory,board,cpu,memory,word,digest,report,auxBase}) {
  const read = name => JSON.parse(fs.readFileSync(path.join(directory,name)))
  const {texts,cells,gates} = read('messages.json')
  const {sides} = read('capacity.json')
  const aux = (a,b) => memory.subarray(auxBase+a,auxBase+b)
  const data = report.koreanRuntime = {phases:{},checks:{},river:[],cells:0,draws:0,inverse:0,
                                      wrapPeak:0,fieldPeak:0,staging:[0x6846,0x684e]}
  const used = new Set(), indexes = new Map(cells.map((c,i)=>[c,i]))
  const guards = [[0x9a0,0x1000],[(sides[0].aux_end+255)&~255,0x5000],
                  [(sides[1].aux_end+255)&~255,0x8000],[0x8f00,0x912b],[0x922b,0x9600],[0xba00,0xc000]]
  let drawing=null
  data.pixelsChecked=0
  data.geometry={}
  data.windowOverruns=[]
  let phaseName=''
  let baseline,west=false,active='',position=0,bankBefore=null,riverGap=null
  function bank() {
    const s=board.getSoftSwitches()
    return ['AUXRAMREAD','AUXRAMWRITE','ALTZP','BSRBANK2','BSRREADRAM','BSR_WRITE'].map(k=>s[k]).join(',')
  }
  function programEnd() {
    let p=word(0x67)
    while (word(p)>p && word(p)<0x4000) p=word(p)
    if (word(p)!==0) throw Error('Invalid Applesoft end '+p)
    return p+2
  }
  function sample(program,overlay,side) {
    const base=word(0x69),arrays=word(0x6d),heap=word(0x6f),top=word(0x73)
    // BASIC reinitializes its zero-page pointers between programs. Only
    // count the high-memory variable arena while it is installed.
    if (base<0x9800 || base>arrays || top<heap || top>=0xc000) return null
    phaseName=[side,program,overlay].join('/')
    const phase=data.phases[phaseName] ||= {
      basicStart:word(0x67),maxProgramEnd:0,maxArrayEnd:0,minHeap:65535,minHeapGap:65535,
      maxVariableBytes:0,maxStringBytes:0,statementSamples:0,sectorReads:0
    }
    phase.maxArrayEnd=Math.max(phase.maxArrayEnd,arrays)
    phase.minHeap=Math.min(phase.minHeap,heap)
    phase.minHeapGap=Math.min(phase.minHeapGap,heap-arrays)
    phase.maxVariableBytes=Math.max(phase.maxVariableBytes,arrays-base)
    phase.maxStringBytes=Math.max(phase.maxStringBytes,top-heap)
    if (heap<arrays) throw Error('Variable/heap overlap at '+phaseName)
    return phase
  }
  return {
    sample(program,overlay,side,pc) {
      const phase=sample(program,overlay,side)
      if (phase) {
        if (pc===0x7db7) phase.sectorReads++
        else phase.statementSamples++
      }
    },
    step(pc,line) {
      if (drawing && pc===drawing.ret) {
        const {x,y,rows,inverse}=drawing
        const geometry=data.geometry[phaseName] ||= {left:280,top:192,right:0,bottom:0}
        geometry.left=Math.min(geometry.left,x)
        geometry.top=Math.min(geometry.top,y)
        geometry.right=Math.max(geometry.right,x+7)
        geometry.bottom=Math.max(geometry.bottom,y+8)
        for (let r=0;r<8;r++) {
          const yy=y+r
          const addr=0x4000+(yy&7)*1024+((yy>>3)&7)*128+(yy>>6)*40
          for (let c=0;c<7;c++) {
            const xx=x+c,expected=((rows[r]>>c)&1)^inverse
            const dot=(memory[addr+Math.floor(xx/7)]>>(xx%7))&1
            if (dot!==expected) throw Error('HGR dot mismatch '+[phaseName,line,x,y,r,c,inverse])
          }
        }
        data.pixelsChecked+=56
        drawing=null
      }
      if (pc===0x1006 && cpu.YReg>=14 && cpu.YReg<28 && board.getSoftSwitches().AUXRAMREAD) {
        if (position!==active.length) throw Error('Truncated message '+active)
        const digit='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'.indexOf(String.fromCharCode(cpu.Accum))
        const id=62*(cpu.YReg-14)+digit
        if (digit<0 || !texts[id]) throw Error('Invalid message ID '+id)
        used.add(id)
        active=texts[id]
        position=0
      } else if (pc===gates.emit_cell) {
        const char=active[position++], index=indexes.get(char)
        if (index===undefined) throw Error('Unexpected Korean cell in '+active)
        const east=index<sides[0].new_cells
        const addr=east?sides[0].font_address+index*8:sides[1].font_address+(index-sides[0].new_cells)*8
        for (let i=0;i<8;i++) if (memory[0x6846+i]!==memory[auxBase+addr+i]) throw Error('Wrong cell for '+char)
        data.cells++
      } else if (pc===gates.emit_ascii) {
        if (cpu.Accum!==active.charCodeAt(position++)) throw Error('Wrong ASCII in '+active)
      } else if (pc===gates.store_buffer) {
        if (cpu.XReg>=80) throw Error('Wrap buffer overflow')
        data.wrapPeak=Math.max(data.wrapPeak,cpu.XReg+1)
      } else if (pc===0x8f13) {
        if (cpu.YReg>240) throw Error('TREED buffer overflow')
        data.fieldPeak=Math.max(data.fieldPeak,cpu.YReg+1)
      } else if (pc===0x762a && (cpu.Accum&127)===31) {
        bankBefore=bank()
        const x=word(0x300)+word(0x303),y=memory[0x302]+memory[0x307]+memory[0x66c4]
        const right=word(0x303)+word(0x305)+1,bottom=memory[0x307]+memory[0x308]+1
        if ((x+7>right || y+8>bottom) && data.windowOverruns.length<12)
          data.windowOverruns.push({phase:phaseName,line,x,y,right,bottom})
        if (x+7>280 || y+8>192) throw Error('Glyph outside display '+[phaseName,line,x,y])
        drawing={x,y,ret:word(0x101+cpu.StackPtr)+1,inverse:cpu.Accum>>7,rows:null}
        data.draws++
        if (cpu.Accum&128) data.inverse++
      } else if (bankBefore!==null && pc===0x763e) {
        if (bankBefore!==bank() || word(0x8c)+word(4)!==0x6846) throw Error('Glyph descriptor or bank changed')
        drawing.rows=memory.slice(0x6846,0x684e)
        bankBefore=null
      }
    },
    checkpoint(name,side) {
      if (!baseline) baseline=guards.map(([a,b])=>digest(aux(a,b)))
      for (const [i,[a,b]] of guards.entries())
        if (digest(aux(a,b))!==baseline[i]) throw Error('Changed auxiliary gap at '+a.toString(16)+' on '+name)
      if (side===2 && !['flip'].includes(name)) west=true
      const checked=[]
      for (let i=0;i<(west?2:1);i++) {
        const s=sides[i], start=i===0?0x8000:0x9600, end=i===0?0x8f00:0xba00
        if (digest(aux(s.font_address,s.aux_end))!==s.aux_data_sha256 ||
            digest(aux(start,end))!==s.aux_dialogue_sha256) throw Error('Auxiliary resource mismatch at '+name+' side '+(i+1))
        checked.push(i+1)
      }
      data.checks[name]=checked
    },
    input(program,overlay,line,side) {
      const phase=sample(program,overlay,side)
      if (phase) phase.maxProgramEnd=Math.max(phase.maxProgramEnd,programEnd())
      if (riverGap && overlay==='RIVER.LIB' && line===30000) {
        if (digest(memory.subarray(riverGap.end,0x4000))!==riverGap.sha) throw Error('Changed river/HGR gap')
        data.river.at(-1).checked=true
        riverGap=null
      }
    },
    river(load) {
      const end=programEnd()
      riverGap={end,sha:digest(memory.subarray(end,0x4000))}
      data.river.push({side:load.side,start:load.target,end,hgr:memory[0xe6]*256,gap:0x4000-end})
    },
    finish() {
      if (position!==active.length || !data.draws || data.pixelsChecked!==56*data.draws) throw Error('Incomplete native text trace')
      data.messageIDs=[...used].sort((a,b)=>a-b)
      data.auxiliaryGuards=guards
    }
  }
}
