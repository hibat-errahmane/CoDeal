import os
from pptx import Presentation
from pptx.util import Inches, Pt, Cm, Emu
from pptx.dml.color import RGBColor as RgbColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from pptx.chart.data import CategoryChartData
from pptx.enum.chart import XL_CHART_TYPE

BASE = r"D:\Hiba-sDocuments\mobile_dev\CoDeal\pitch-deck"
LOGO = os.path.join(BASE, "assets", "logo.png")
NARIMEN = os.path.join(BASE, "assets", "narimen.jpg")
OUT = os.path.join(BASE, "RECONNECT_Pitch_Deck_FR.pptx")

TEAL = RgbColor(0x0D, 0x94, 0x88)
TEAL_DARK = RgbColor(0x0A, 0x7A, 0x70)
NAVY = RgbColor(0x14, 0x2B, 0x32)
CHARCOAL = RgbColor(0x24, 0x3B, 0x46)
AMBER = RgbColor(0xE5, 0xA3, 0x4B)
OFFWHITE = RgbColor(0xF8, 0xFA, 0xF7)
WHITE = RgbColor(0xFF, 0xFF, 0xFF)
MUTED = RgbColor(0x5F, 0x74, 0x80)
LINE = RgbColor(0xD9, 0xE5, 0xE3)
SOFT = RgbColor(0xE6, 0xF6, 0xF4)
SOFT_AMBER = RgbColor(0xFB, 0xF1, 0xE3)

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
blank = prs.slide_layouts[6] if len(prs.slide_layouts) > 6 else prs.slide_layouts[5]

def add_bg(slide, color=OFFWHITE):
    bg = slide.background.fill
    bg.solid()
    bg.fore_color.rgb = color

def add_textbox(slide, left, top, width, height, text="", font_size=14, color=CHARCOAL, bold=False,
                align=PP_ALIGN.LEFT, italic=False, font_name="Calibri", valign=MSO_ANCHOR.TOP,
                wrap=True, line_spacing=None):
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = wrap
    tf.auto_size = None
    try:
        tf.vertical_anchor = valign
    except Exception:
        pass
    p = tf.paragraphs[0]
    p.alignment = align
    if line_spacing:
        p.line_spacing = line_spacing
    run = p.add_run()
    run.text = text
    run.font.size = Pt(font_size)
    run.font.color.rgb = color
    run.font.bold = bold
    run.font.italic = italic
    run.font.name = font_name
    return txBox

def add_para(tf, text, font_size=12, color=CHARCOAL, bold=False, align=PP_ALIGN.LEFT, italic=False,
             font_name="Calibri", space_before=0, space_after=4, line_spacing=None, bullet=False, level=0):
    p = tf.add_paragraph()
    p.alignment = align
    if bullet:
        p.bullet = True
        p.level = level
    if line_spacing:
        p.line_spacing = line_spacing
    try:
        p.space_before = Pt(space_before)
        p.space_after = Pt(space_after)
    except Exception:
        pass
    run = p.add_run()
    run.text = text
    run.font.size = Pt(font_size)
    run.font.color.rgb = color
    run.font.bold = bold
    run.font.italic = italic
    run.font.name = font_name
    return p

def set_frame_text(tf, text, font_size=12, color=CHARCOAL, bold=False, align=PP_ALIGN.LEFT, italic=False,
                   font_name="Calibri", line_spacing=None):
    tf.clear()
    p = tf.paragraphs[0]
    p.alignment = align
    if line_spacing:
        p.line_spacing = line_spacing
    run = p.add_run()
    run.text = text
    run.font.size = Pt(font_size)
    run.font.color.rgb = color
    run.font.bold = bold
    run.font.italic = italic
    run.font.name = font_name
    return p

def add_shape(slide, shape_type, left, top, width, height, fill=None, line=None, line_width=Pt(1)):
    shape = slide.shapes.add_shape(shape_type, left, top, width, height)
    if fill is None:
        shape.fill.background()
    else:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill
    if line is None:
        shape.line.fill.background()
    else:
        shape.line.color.rgb = line
        shape.line.width = line_width
    return shape

def add_rounded_box(slide, left, top, width, height, fill=WHITE, line=LINE):
    return add_shape(slide, MSO_SHAPE.ROUNDED_RECTANGLE, left, top, width, height, fill=fill, line=line)

def add_circle(slide, left, top, size, fill=SOFT, line=LINE):
    return add_shape(slide, MSO_SHAPE.OVAL, left, top, size, size, fill=fill, line=line)

def topbar(slide, slide_num, total=4):
    # logo
    if os.path.exists(LOGO):
        slide.shapes.add_picture(LOGO, Inches(0.55), Inches(0.28), height=Inches(0.45))
    # tagline
    add_textbox(slide, Inches(2.6), Inches(0.36), Inches(5.5), Inches(0.3),
                "FROM SCREEN TIME TO HUMAN TIME", font_size=9, color=TEAL, bold=True)
    # thin line
    add_shape(slide, MSO_SHAPE.RECTANGLE, Inches(2.45), Inches(0.33), Inches(0.02), Inches(0.35), fill=RgbColor(0xCF,0xE2,0xDF), line=None)
    # number
    add_textbox(slide, Inches(11.8), Inches(0.35), Inches(1.0), Inches(0.3),
                f"{slide_num:02d} / {total:02d}", font_size=11, color=MUTED, bold=True, align=PP_ALIGN.RIGHT)
    # accent line
    add_shape(slide, MSO_SHAPE.RECTANGLE, Inches(0.55), Inches(0.9), Inches(0.6), Inches(0.05), fill=AMBER, line=None)

def footer(slide, extra="Confidentiel"):
    add_shape(slide, MSO_SHAPE.RECTANGLE, Inches(0.55), Inches(7.05), Inches(12.233), Inches(0.01), fill=RgbColor(0xDF,0xE8,0xE6), line=None)
    add_textbox(slide, Inches(0.55), Inches(7.12), Inches(6), Inches(0.25),
                "RECONNECT — Pitch investisseur", font_size=9, color=RgbColor(0x8A,0x9A,0xA0))
    add_textbox(slide, Inches(7.5), Inches(7.12), Inches(5.28), Inches(0.25),
                extra, font_size=8, color=RgbColor(0x93,0xA5,0xAB), bold=True, align=PP_ALIGN.RIGHT)

def title_block(slide, eyebrow, title, title_accent=None, subtitle=""):
    add_textbox(slide, Inches(0.85), Inches(1.0), Inches(6), Inches(0.25),
                eyebrow.upper(), font_size=10, color=TEAL, bold=True)
    # title
    tb = add_textbox(slide, Inches(0.55), Inches(1.25), Inches(11.8), Inches(0.8),
                     "", font_size=32, color=NAVY, bold=True)
    tf = tb.text_frame
    tf.clear()
    p = tf.paragraphs[0]
    p.alignment = PP_ALIGN.LEFT
    run = p.add_run()
    run.text = title
    run.font.size = Pt(32)
    run.font.color.rgb = NAVY
    run.font.bold = True
    run.font.name = "Calibri"
    if title_accent:
        run2 = p.add_run()
        run2.text = title_accent
        run2.font.size = Pt(32)
        run2.font.color.rgb = TEAL
        run2.font.bold = True
        run2.font.name = "Calibri"
    if subtitle:
        add_textbox(slide, Inches(0.55), Inches(2.05), Inches(10.5), Inches(0.5),
                    subtitle, font_size=13, color=MUTED, bold=False)
