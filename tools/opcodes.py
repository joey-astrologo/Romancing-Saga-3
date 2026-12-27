"""65C816 opcode rows, lengths and WLA-DX operand syntax."""
# A colon separates mnemonic from addressing mode. E, M and X apply at fetch.
_ROWS = (
    "brk:sig ora:pre cop:sig ora:sr tsb:dp ora:dp asl:dp ora:ptr php ora:m asl:a phd tsb:abs ora:abs asl:abs ora:long",
    "bpl:rel ora:post ora:dpi ora:sry trb:dp ora:dpx asl:dpx ora:ptry clc ora:absy inc:a tcs trb:abs ora:absx asl:absx ora:longx",
    "jsr:abs and:pre jsl:long and:sr bit:dp and:dp rol:dp and:ptr plp and:m rol:a pld bit:abs and:abs rol:abs and:long",
    "bmi:rel and:post and:dpi and:sry bit:dpx and:dpx rol:dpx and:ptry sec and:absy dec:a tsc bit:absx and:absx rol:absx and:longx",
    "rti eor:pre wdm:sig eor:sr mvp:move eor:dp lsr:dp eor:ptr pha eor:m lsr:a phk jmp:abs eor:abs lsr:abs eor:long",
    "bvc:rel eor:post eor:dpi eor:sry mvn:move eor:dpx lsr:dpx eor:ptry cli eor:absy phy tcd jml:long eor:absx lsr:absx eor:longx",
    "rts adc:pre per:per adc:sr stz:dp adc:dp ror:dp adc:ptr pla adc:m ror:a rtl jmp:ind adc:abs ror:abs adc:long",
    "bvs:rel adc:post adc:dpi adc:sry stz:dpx adc:dpx ror:dpx adc:ptry sei adc:absy ply tdc jmp:table adc:absx ror:absx adc:longx",
    "bra:rel sta:pre brl:far sta:sr sty:dp sta:dp stx:dp sta:ptr dey bit:m txa phb sty:abs sta:abs stx:abs sta:long",
    "bcc:rel sta:post sta:dpi sta:sry sty:dpx sta:dpx stx:dpy sta:ptry tya sta:absy txs txy stz:abs sta:absx stz:absx sta:longx",
    "ldy:x lda:pre ldx:x lda:sr ldy:dp lda:dp ldx:dp lda:ptr tay lda:m tax plb ldy:abs lda:abs ldx:abs lda:long",
    "bcs:rel lda:post lda:dpi lda:sry ldy:dpx lda:dpx ldx:dpy lda:ptry clv lda:absy tsx tyx ldy:absx lda:absx ldx:absy lda:longx",
    "cpy:x cmp:pre rep:mask cmp:sr cpy:dp cmp:dp dec:dp cmp:ptr iny cmp:m dex wai cpy:abs cmp:abs dec:abs cmp:long",
    "bne:rel cmp:post cmp:dpi cmp:sry pei:pei cmp:dpx dec:dpx cmp:ptry cld cmp:absy phx stp jml:vector cmp:absx dec:absx cmp:longx",
    "cpx:x sbc:pre sep:mask sbc:sr cpx:dp sbc:dp inc:dp sbc:ptr inx sbc:m nop xba cpx:abs sbc:abs inc:abs sbc:long",
    "beq:rel sbc:post sbc:dpi sbc:sry pea:pea sbc:dpx inc:dpx sbc:ptry sed sbc:absy plx xce jsr:table sbc:absx inc:absx sbc:longx",
)
OPS = {16*i+j: spec.replace(":", " ") for i, row in enumerate(_ROWS)
       for j, spec in enumerate(row.split())}
LENGTH = {"": 1, "a": 1, "mask": 2, "sig": 2, "rel": 2, "far": 3,
          "dp": 2, "dpx": 2, "dpy": 2, "ptr": 2, "ptry": 2, "dpi": 2,
          "pre": 2, "post": 2, "sr": 2, "sry": 2, "abs": 3, "absx": 3,
          "absy": 3, "long": 4, "longx": 4, "table": 3, "ind": 3,
          "vector": 3, "move": 3, "per": 3, "pea": 3, "pei": 2}

OPERANDS = {
    "": "", "a": " a", "dp": ".b {}", "dpx": ".b {},x", "dpy": ".b {},y",
    "abs": ".w {}", "long": ".l {}", "longx": ".l {},x",
    "absx": ".w {},x", "absy": ".w {},y", "ptr": " [{}]", "ptry": " [{}],y",
    "pre": " ({},x)", "post": " ({}),y", "dpi": " ({})",
    "sr": " {},s", "sry": " ({},s),y", "sig": " {}", "pea": ".w {}",
    "pei": " ({})", "per": " {}", "mask": " #{}", "table": " ({},x)",
    "vector": " [{}]", "ind": " ({})",
}
