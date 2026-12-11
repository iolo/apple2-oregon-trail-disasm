// Instrument the disposable fixture at native entry points. Read the glyphs
// back from the emulated HGR page and check those pixels separately on the host.
module.exports = function probe({board, cpu, memory, word, capture, report, numberValue}) {
  const result = report.probe = {draws:[], dialogue:'', decoded:[], rivers:[], wraps:[]}
  let oldLine, rendering, guard, currentDraw
  const banks = () => {
    const s = board.getSoftSwitches()
    return ['AUXRAMREAD','AUXRAMWRITE','ALTZP','BSRBANK2','BSRREADRAM','BSR_WRITE'].map(k=>s[k])
  }
  return {
    step(pc, line, side) {
      if (line !== oldLine) {
        if (oldLine===151 && line===152) capture('probe-wrap','')
        if (oldLine===152 && line===153) {
          capture('probe-heading','')
          result.headingWidth = numberValue('Z')
        }
        if (oldLine===155 && line===140) capture('probe-trade','')
        oldLine=line
      }
      if (line===150 && pc===0x6115) result.dialogue += String.fromCharCode(cpu.Accum & 127)
      if (line===151 && pc===0x612e) result.decoded.push(cpu.Accum)
      if (line===151 && pc===0x62bc) result.wraps.push(memory[0x428+cpu.XReg])
      if (pc===0x762a) {
        const glyph=cpu.Accum&127
        if (glyph===30 || glyph===31) {
          currentDraw={side,line,glyph,inverse:!!(cpu.Accum&128), x:word(0x300)+word(0x303),
                       y:memory[0x302]+memory[0x307], before:banks()}
          result.draws.push(currentDraw)
          rendering=true
        }
      }
      if (rendering && pc===0x763e) {
        const cell=word(0x8c)+word(4)
        currentDraw.rows=Array.from(memory.subarray(cell,cell+8))
        currentDraw.after=banks()
        if (JSON.stringify(currentDraw.before)!==JSON.stringify(currentDraw.after))
          throw Error('Glyph lookup changed caller bank selection')
        rendering=false
      }
    },
    river(load) {
      let end=word(0x67)
      while (word(end)>end && word(end)<0x4000) end=word(end)
      if (word(end)!==0) throw Error('Invalid live BASIC link '+end)
      end+=2
      // The overlay loader has finished. Guard the spare bytes up to HGR
      // through the river prompt. This does not reserve or alter game data.
      guard={start:end, baseline:Buffer.from(memory.slice(end,0x4000))}
      result.rivers.push({side:load.side, basicStart:word(0x67), overlayStart:load.target,
                          end, page:memory[0xe6]*256, guardBytes:0x4000-end})
    },
    atPrompt() {
      if (guard) {
        if (!Buffer.from(memory.subarray(guard.start,0x4000)).equals(guard.baseline))
          throw Error('Spare bytes after river overlay changed during encounter')
        result.rivers.at(-1).checkedAtPrompt=true
        guard=null
      }
    }
  }
}
