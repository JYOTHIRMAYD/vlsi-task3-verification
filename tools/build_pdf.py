import os, re, datetime
from xml.sax.saxutils import escape
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.lib import colors
from reportlab.lib.utils import ImageReader
from reportlab.platypus import (SimpleDocTemplate, Paragraph, Spacer, Table,
                                TableStyle, Image, Preformatted, PageBreak)

OUT = "docs/Task3_Project_Documentation.pdf"
AVAIL = A4[0] - 3.6 * cm
ss = getSampleStyleSheet()
TITLE = ParagraphStyle("T", parent=ss["Title"], fontSize=21, leading=26)
SUB = ParagraphStyle("S", parent=ss["BodyText"], fontSize=13, leading=17, alignment=1, spaceAfter=10)
H1 = ParagraphStyle("H1", parent=ss["Heading1"], fontSize=16, spaceBefore=6, spaceAfter=8)
H2 = ParagraphStyle("H2", parent=ss["Heading2"], fontSize=12.5, spaceBefore=8, spaceAfter=5)
H3 = ParagraphStyle("H3", parent=ss["Heading3"], fontSize=10.5, spaceBefore=6, spaceAfter=3)
BODY = ParagraphStyle("B", parent=ss["BodyText"], fontSize=10, leading=13.5, spaceAfter=4)
BUL = ParagraphStyle("Bul", parent=BODY, leftIndent=14, bulletIndent=4)
CELL = ParagraphStyle("C", parent=BODY, fontSize=7.8, leading=9.6, spaceAfter=0)
CAP = ParagraphStyle("Cap", parent=BODY, fontSize=8.5, alignment=1, textColor=colors.HexColor("#444444"))
CODE = ParagraphStyle("Code", fontName="Courier", fontSize=6.0, leading=7.3)

MAP = {"\u2013": "-", "\u2014": "-", "\u2018": "'", "\u2019": "'", "\u201c": '"', "\u201d": '"', "\u2192": "->"}

def clean(s):
    for k, v in MAP.items():
        s = s.replace(k, v)
    return s.encode("latin-1", "replace").decode("latin-1")

def inline(s):
    s = escape(clean(s))
    s = re.sub(r"`([^`]+)`", r'<font name="Courier">\1</font>', s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", s)
    return s

def read(path):
    if not os.path.exists(path):
        print("WARNING missing:", path)
        return None
    with open(path, encoding="utf-8", errors="replace") as f:
        return f.read()

def make_table(rows):
    n = max(len(r) for r in rows)
    rows = [r + [""] * (n - len(r)) for r in rows]
    w = [min(max(len(r[j]) for r in rows), 40) + 5 for j in range(n)]
    tot = float(sum(w))
    cw = [AVAIL * x / tot for x in w]
    data = []
    for i, r in enumerate(rows):
        data.append([Paragraph(("<b>%s</b>" % inline(c)) if i == 0 else inline(c), CELL) for c in r])
    t = Table(data, colWidths=cw, repeatRows=1)
    t.setStyle(TableStyle([
        ("GRID", (0, 0), (-1, -1), 0.4, colors.grey),
        ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#DDE6F0")),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("LEFTPADDING", (0, 0), (-1, -1), 3), ("RIGHTPADDING", (0, 0), (-1, -1), 3),
        ("TOPPADDING", (0, 0), (-1, -1), 2), ("BOTTOMPADDING", (0, 0), (-1, -1), 2)]))
    return t

def md(path):
    txt = read(path)
    if txt is None:
        return [Paragraph("(missing: %s)" % path, BODY)]
    out, lines, i = [], txt.split("\n"), 0
    while i < len(lines):
        ln = lines[i].rstrip()
        if ln.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if not all(re.fullmatch(r":?-{3,}:?", c) for c in cells):
                    rows.append(cells)
                i += 1
            out += [make_table(rows), Spacer(1, 6)]
            continue
        m = re.match(r"(#+)\s+(.*)", ln)
        if m:
            lvl = len(m.group(1))
            if lvl >= 2:
                out.append(Paragraph(inline(m.group(2)), H2 if lvl == 2 else H3))
        elif ln.startswith("- "):
            out.append(Paragraph(inline(ln[2:]), BUL, bulletText="\u2022"))
        elif ln.strip():
            out.append(Paragraph(inline(ln), BODY))
        i += 1
    return out

def listing(path):
    txt = read(path)
    if txt is None:
        return [Paragraph("(missing: %s)" % path, BODY)]
    return [Paragraph(inline(path), H3), Preformatted(txt.replace("\t", "    "), CODE), Spacer(1, 8)]

def figure(path, caption, maxh=11 * cm):
    if not os.path.exists(path):
        print("WARNING missing:", path)
        return [Paragraph("(missing figure: %s)" % path, BODY)]
    w, h = ImageReader(path).getSize()
    s = min(AVAIL / float(w), maxh / float(h))
    return [Image(path, w * s, h * s), Paragraph(inline(caption), CAP), Spacer(1, 8)]

def results_table():
    rows = [["Testbench", "Output file", "Result"]]
    items = [("ALU 8-bit", "sim/alu_output.txt", "==="), ("ALU 16-bit", "sim/alu16_output.txt", "==="),
             ("ALU 32-bit", "sim/alu32_output.txt", "==="), ("RAM 16x8", "sim/ram_output.txt", "RAM:"),
             ("ROM 16x8", "sim/rom_output.txt", "ROM:"), ("Counter + traffic light", "sim/ctrl_output.txt", "finished")]
    for name, f, key in items:
        t = read(f) or ""
        lines = t.split("\n")
        hit = [l.strip() for l in lines if key in l and "PASS" not in l and "FAIL" not in l]
        res = hit[0] if hit else "n/a"
        if "ctrl" in f:
            res += "; assertion ERROR lines: %d" % sum(1 for l in lines if "ERROR" in l)
        rows.append([name, f, res])
    return make_table(rows)

def footer(c, d):
    c.saveState()
    c.setFont("Helvetica", 8)
    c.drawString(1.8 * cm, 1.0 * cm, "Task 3 - RTL Verification | Intern ID SG2884")
    c.drawRightString(A4[0] - 1.8 * cm, 1.0 * cm, "Page %d" % d.page)
    c.restoreState()

story = [Spacer(1, 3 * cm),
         Paragraph("Industry-Oriented Internship Program on VLSI Design and Semiconductor Engineering", TITLE),
         Paragraph("Task 3: RTL Verification, SystemVerilog Fundamentals, Assertions, Memory Design and Arithmetic Logic Unit", SUB),
         Paragraph("Mini Project: Parameterized 8-bit ALU with Verification Environment", SUB), Spacer(1, 1 * cm),
         make_table([["Item", "Details"],
                     ["Name", "T R Jyothirmay Dikshith"], ["Intern ID", "SG2884"],
                     ["Internship", "Sumerix Global - VLSI Design and Semiconductor Engineering"],
                     ["College", "Dr. Ambedkar Institute of Technology, Bangalore (VTU)"],
                     ["GitHub", "https://github.com/JYOTHIRMAYD/vlsi-task3-verification"],
                     ["Tools", "Icarus Verilog 12.0, GTKWave 3.3.126, VS Code, Git, draw.io"],
                     ["Date", datetime.date.today().strftime("%d %B %Y")]]),
         PageBreak()]

story += [Paragraph("1. Introduction", H1),
          Paragraph("This report documents Task 3: RTL verification fundamentals, SystemVerilog rewrites, assertions, a 16x8 single-port RAM and ROM, and a parameterized ALU verified with self-checking testbenches. All blocks were simulated with Icarus Verilog and analysed in GTKWave. Results, bugs and waveforms are recorded in the sections below.", BODY)]
story += [Paragraph("2. Verification Plan", H1)] + md("docs/verification_plan.md")
story += [Paragraph("3. SystemVerilog Implementation", H1)] + md("docs/sv_vs_verilog.md")
story += listing("rtl/counter.sv") + listing("rtl/traffic_light.sv")
story += [Paragraph("4. ALU Design", H1),
          Paragraph("The ALU is parameterized by WIDTH (tested at 8, 16 and 32 bits) and selects the result with a 4-bit opcode. It provides carry, zero and invalid flags.", BODY),
          make_table([["Opcode", "Operation", "Notes"], ["0000", "ADD", "carry = carry-out"], ["0001", "SUB", "carry = borrow"],
                      ["0010", "AND", ""], ["0011", "OR", ""], ["0100", "XOR", ""], ["0101", "NOT a", ""],
                      ["0110", "Shift left", "shift amount = b"], ["0111", "Shift right", "shift amount = b"],
                      ["1000", "MUL", "low WIDTH bits; carry = overflow"], ["1001", "EQ", "result 1 if a == b"],
                      ["1010-1111", "Invalid", "result 0, invalid = 1"]]), Spacer(1, 8)]
story += figure("docs/diagrams/alu_block_diagram.png", "Figure 1: ALU block diagram", 12 * cm)
story += listing("rtl/alu.sv")
story += [Paragraph("5. Memory Design", H1),
          Paragraph("The RAM is 16x8 with registered write and asynchronous read. The ROM is 16x8 and returns {addr, addr} at each address.", BODY)]
story += figure("docs/diagrams/memory_block_diagram.png", "Figure 2: Memory block diagram", 8 * cm)
story += listing("rtl/ram_sp.sv") + listing("rtl/rom.sv")
story += [Paragraph("6. Assertions", H1),
          Paragraph("Icarus Verilog does not support concurrent assertions, so the checks are immediate-style, sampled at the clock edge, and report with $error.", BODY)]
story += listing("assertions/alu_assertions.sv") + listing("assertions/counter_assertions.sv") + listing("assertions/fsm_assertions.sv")
story += [Paragraph("7. Testbenches and Simulation Results", H1),
          Paragraph("All testbenches are self-checking: directed normal, boundary, invalid-input and reset cases, plus 200 random ALU tests against a reference model. Testbench source is in Appendix A.", BODY),
          results_table(), Spacer(1, 8)]
story += [Paragraph("8. Test Case Matrix", H1)] + md("docs/test_case_matrix.md")
story += [PageBreak(), Paragraph("9. Waveform Analysis", H1)] + md("docs/waveform_analysis.md")
for f, cap in [("alu_waveform", "Figure 3: ALU waveform (all test groups)"),
               ("ram_write", "Figure 4: RAM writes"), ("ram_readback", "Figure 5: RAM readback"),
               ("ram_we_low", "Figure 6: RAM with we=0 (no write)"), ("rom_waveform", "Figure 7: ROM read of all addresses"),
               ("ctrl_traffic_cycle", "Figure 8: Traffic light state sequence"),
               ("ctrl_counter_wrap", "Figure 9: Counter wrap from 15 to 0"),
               ("ctrl_hold_reset", "Figure 10: Counter hold and mid-run reset")]:
    story += figure("docs/screenshots/%s.png" % f, cap)
story += [Paragraph("10. Bug Report", H1)] + md("docs/bug_report.md")
bug = read("sim/ctrl_bug_output.txt")
if bug:
    ev = [l for l in bug.split("\n") if l.strip()][:14]
    story += [Paragraph("Evidence: assertion output from the injected-bug run (sim/ctrl_bug_output.txt)", H3),
              Preformatted("\n".join(ev), CODE), Spacer(1, 8)]
story += [Paragraph("11. Conclusion", H1),
          Paragraph("The parameterized ALU, 16x8 RAM and 16x8 ROM were designed in SystemVerilog and verified with self-checking testbenches and assertions. All tests passed, an injected counter bug was detected by an assertion, and every waveform was reviewed. These blocks are ready to be reused in the datapath of the 32-bit RISC processor and as the basis for the FPGA flow in Task 4.", BODY),
          PageBreak(), Paragraph("Appendix A: Testbench Source", H1)]
for p in ["tb/alu_tb.sv", "tb/ram_tb.sv", "tb/rom_tb.sv", "tb/ctrl_tb.sv"]:
    story += listing(p)

doc = SimpleDocTemplate(OUT, pagesize=A4, leftMargin=1.8 * cm, rightMargin=1.8 * cm,
                        topMargin=1.8 * cm, bottomMargin=1.8 * cm,
                        title="Task 3 Project Documentation", author="T R Jyothirmay Dikshith")
doc.build(story, onFirstPage=footer, onLaterPages=footer)
print("Created", OUT)
