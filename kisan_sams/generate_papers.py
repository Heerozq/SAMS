from docx import Document
from docx.shared import Pt, Inches, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.section import WD_ORIENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import os

TITLE = "Kisan SAMS: An AI and IoT-Enabled Mobile Platform for Smart Farm Management with Offline-First Multi-Lingual Support"

AUTHORS = "Author Name¹, Co-Author Name²"
AFFILIATIONS = "¹Department of Computer Science, University Name, City, Country\n²Department of Information Technology, University Name, City, Country"
EMAILS = "author@email.com, coauthor@email.com"

ABSTRACT_PARAGRAPHS = [
    "A large number of agricultural mobile applications exist today, yet most of them fall short when it comes to serving rural Indian farmers — they require continuous internet connectivity, operate exclusively in English, and present interfaces that are not intuitive for users with limited digital literacy. Recognizing these practical limitations, this paper presents Kisan SAMS (Smart Agriculture Monitoring System), a mobile application purpose-built to address the on-ground realities faced by smallholder farming communities across India.",
    "The application is developed using the Flutter framework, enabling deployment on both Android and iOS through a unified codebase. A key architectural decision was the adoption of an offline-first data strategy using Hive for local storage, which allows farmers to access their crop records, sensor data, and personalized recommendations without depending on network availability — a frequent constraint in rural regions. The system incorporates IoT-based sensor data processing to monitor soil parameters and environmental conditions, presenting these readings through intuitive visualizations that support informed decision-making at the field level. Additionally, a Generative AI-powered conversational assistant, built on Google's Gemini model, enables farmers to seek context-specific guidance on crop management, pest identification, and agronomic best practices through natural language interaction.",
    "A distinguishing aspect of Kisan SAMS is its deep commitment to regional accessibility. The entire user interface — including the onboarding workflow, navigation labels, and content descriptions — is localized in four languages: English, Hindi, Gujarati, and Marathi. This ensures that farmers in states like Maharashtra and Gujarat can operate the application entirely in their native language. Furthermore, the platform consolidates several commonly needed agricultural tools into a single interface: real-time mandi (market) prices to assist with selling decisions, a structured repository of central and state government schemes, location-based weather forecasts, and a peer community forum for knowledge exchange among farmers.",
    "Through the integration of localized multi-lingual access, AI-assisted advisory, IoT-driven field monitoring, and offline resilience, Kisan SAMS offers a cohesive and practical solution for modern farm management. This paper details the system design, implementation methodology, key technical decisions, and outlines the planned roadmap for future enhancements including cloud synchronization and expanded regional coverage.",
]

KEYWORDS = "Smart Agriculture, IoT, Flutter, Generative AI, Offline-First Architecture, Multi-Lingual Localization, Farm Management"

OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "research_paper")
os.makedirs(OUTPUT_DIR, exist_ok=True)


# ─────────────────────────────────────────────
# IEEE FORMAT
# ─────────────────────────────────────────────
def make_ieee():
    doc = Document()

    # Page setup
    section = doc.sections[0]
    section.page_width = Inches(8.5)
    section.page_height = Inches(11)
    section.top_margin = Inches(0.75)
    section.bottom_margin = Inches(1.0)
    section.left_margin = Inches(0.625)
    section.right_margin = Inches(0.625)

    # --- Two-column layout via section columns ---
    sectPr = section._sectPr
    cols = OxmlElement('w:cols')
    cols.set(qn('w:num'), '2')
    cols.set(qn('w:space'), '360')  # 0.25 inch gap
    cols.set(qn('w:equalWidth'), '1')
    sectPr.append(cols)

    # --- Title ---
    title_para = doc.add_paragraph()
    title_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title_para.paragraph_format.space_after = Pt(12)
    title_para.paragraph_format.space_before = Pt(6)
    run = title_para.add_run(TITLE)
    run.bold = True
    run.font.size = Pt(24)
    run.font.name = 'Times New Roman'

    # --- Authors ---
    auth_para = doc.add_paragraph()
    auth_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    auth_para.paragraph_format.space_after = Pt(2)
    run = auth_para.add_run(AUTHORS)
    run.font.size = Pt(11)
    run.font.name = 'Times New Roman'

    # --- Affiliations ---
    aff_para = doc.add_paragraph()
    aff_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    aff_para.paragraph_format.space_after = Pt(2)
    run = aff_para.add_run(AFFILIATIONS)
    run.font.size = Pt(9)
    run.font.name = 'Times New Roman'
    run.italic = True

    # --- Emails ---
    email_para = doc.add_paragraph()
    email_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    email_para.paragraph_format.space_after = Pt(16)
    run = email_para.add_run(EMAILS)
    run.font.size = Pt(9)
    run.font.name = 'Times New Roman'

    # --- Horizontal rule ---
    hr_para = doc.add_paragraph()
    hr_para.paragraph_format.space_after = Pt(6)
    pPr = hr_para._p.get_or_add_pPr()
    pBdr = OxmlElement('w:pBdr')
    bottom = OxmlElement('w:bottom')
    bottom.set(qn('w:val'), 'single')
    bottom.set(qn('w:sz'), '6')
    bottom.set(qn('w:space'), '1')
    bottom.set(qn('w:color'), '000000')
    pBdr.append(bottom)
    pPr.append(pBdr)

    # --- Abstract heading (IEEE style: italic, bold) ---
    abs_heading = doc.add_paragraph()
    abs_heading.alignment = WD_ALIGN_PARAGRAPH.CENTER
    abs_heading.paragraph_format.space_after = Pt(6)
    run = abs_heading.add_run("Abstract")
    run.bold = True
    run.italic = True
    run.font.size = Pt(9)
    run.font.name = 'Times New Roman'

    # --- Abstract body (IEEE: italic, justified, 9pt) ---
    for para_text in ABSTRACT_PARAGRAPHS:
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        para.paragraph_format.space_after = Pt(4)
        para.paragraph_format.first_line_indent = Inches(0.25)
        run = para.add_run(para_text)
        run.italic = True
        run.font.size = Pt(9)
        run.font.name = 'Times New Roman'

    # --- Keywords ---
    kw_para = doc.add_paragraph()
    kw_para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    kw_para.paragraph_format.space_before = Pt(6)
    kw_para.paragraph_format.space_after = Pt(10)
    run_label = kw_para.add_run("Keywords—")
    run_label.bold = True
    run_label.italic = True
    run_label.font.size = Pt(9)
    run_label.font.name = 'Times New Roman'
    run_kw = kw_para.add_run(KEYWORDS)
    run_kw.italic = True
    run_kw.font.size = Pt(9)
    run_kw.font.name = 'Times New Roman'

    # --- Horizontal rule ---
    hr_para2 = doc.add_paragraph()
    hr_para2.paragraph_format.space_after = Pt(10)
    pPr2 = hr_para2._p.get_or_add_pPr()
    pBdr2 = OxmlElement('w:pBdr')
    bottom2 = OxmlElement('w:bottom')
    bottom2.set(qn('w:val'), 'single')
    bottom2.set(qn('w:sz'), '6')
    bottom2.set(qn('w:space'), '1')
    bottom2.set(qn('w:color'), '000000')
    pBdr2.append(bottom2)
    pPr2.append(pBdr2)

    # --- Section I: Introduction placeholder ---
    intro_heading = doc.add_paragraph()
    intro_heading.alignment = WD_ALIGN_PARAGRAPH.CENTER
    intro_heading.paragraph_format.space_before = Pt(10)
    intro_heading.paragraph_format.space_after = Pt(6)
    run = intro_heading.add_run("I. INTRODUCTION")
    run.font.size = Pt(10)
    run.font.name = 'Times New Roman'
    run.font.all_caps = True

    placeholder = doc.add_paragraph()
    placeholder.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    placeholder.paragraph_format.first_line_indent = Inches(0.25)
    run = placeholder.add_run("[Introduction content will be added here.]")
    run.font.size = Pt(10)
    run.font.name = 'Times New Roman'
    run.font.color.rgb = RGBColor(128, 128, 128)

    path = os.path.join(OUTPUT_DIR, "Kisan_SAMS_IEEE_Format.docx")
    doc.save(path)
    print(f"✅ IEEE format saved: {path}")


# ─────────────────────────────────────────────
# SPRINGER FORMAT (LNCS style)
# ─────────────────────────────────────────────
def make_springer():
    doc = Document()

    # Page setup (A4 single column, Springer LNCS margins)
    section = doc.sections[0]
    section.page_width = Cm(21.0)
    section.page_height = Cm(29.7)
    section.top_margin = Cm(4.75)
    section.bottom_margin = Cm(5.68)
    section.left_margin = Cm(4.68)
    section.right_margin = Cm(4.48)

    # --- Title ---
    title_para = doc.add_paragraph()
    title_para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    title_para.paragraph_format.space_after = Pt(18)
    title_para.paragraph_format.space_before = Pt(0)
    run = title_para.add_run(TITLE)
    run.bold = True
    run.font.size = Pt(14)
    run.font.name = 'Times New Roman'

    # --- Authors ---
    auth_para = doc.add_paragraph()
    auth_para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    auth_para.paragraph_format.space_after = Pt(4)
    run = auth_para.add_run(AUTHORS)
    run.font.size = Pt(11)
    run.font.name = 'Times New Roman'

    # --- Affiliations ---
    aff_para = doc.add_paragraph()
    aff_para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    aff_para.paragraph_format.space_after = Pt(4)
    run = aff_para.add_run(AFFILIATIONS)
    run.font.size = Pt(9)
    run.font.name = 'Times New Roman'
    run.italic = True

    # --- Emails ---
    email_para = doc.add_paragraph()
    email_para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    email_para.paragraph_format.space_after = Pt(20)
    run = email_para.add_run(EMAILS)
    run.font.size = Pt(9)
    run.font.name = 'Times New Roman'
    run.font.color.rgb = RGBColor(0, 0, 180)

    # --- Abstract heading ---
    abs_heading = doc.add_paragraph()
    abs_heading.alignment = WD_ALIGN_PARAGRAPH.LEFT
    abs_heading.paragraph_format.space_after = Pt(6)
    run = abs_heading.add_run("Abstract.")
    run.bold = True
    run.font.size = Pt(10)
    run.font.name = 'Times New Roman'

    # --- Abstract body (Springer: regular, justified, 10pt) ---
    for para_text in ABSTRACT_PARAGRAPHS:
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        para.paragraph_format.space_after = Pt(6)
        para.paragraph_format.first_line_indent = Cm(0.5)
        run = para.add_run(para_text)
        run.font.size = Pt(10)
        run.font.name = 'Times New Roman'

    # --- Keywords ---
    kw_para = doc.add_paragraph()
    kw_para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    kw_para.paragraph_format.space_before = Pt(8)
    kw_para.paragraph_format.space_after = Pt(16)
    run_label = kw_para.add_run("Keywords: ")
    run_label.bold = True
    run_label.font.size = Pt(10)
    run_label.font.name = 'Times New Roman'
    run_kw = kw_para.add_run(KEYWORDS)
    run_kw.font.size = Pt(10)
    run_kw.font.name = 'Times New Roman'

    # --- Section 1: Introduction placeholder ---
    intro_heading = doc.add_paragraph()
    intro_heading.alignment = WD_ALIGN_PARAGRAPH.LEFT
    intro_heading.paragraph_format.space_before = Pt(12)
    intro_heading.paragraph_format.space_after = Pt(6)
    run = intro_heading.add_run("1   Introduction")
    run.bold = True
    run.font.size = Pt(12)
    run.font.name = 'Times New Roman'

    placeholder = doc.add_paragraph()
    placeholder.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    placeholder.paragraph_format.first_line_indent = Cm(0.5)
    run = placeholder.add_run("[Introduction content will be added here.]")
    run.font.size = Pt(10)
    run.font.name = 'Times New Roman'
    run.font.color.rgb = RGBColor(128, 128, 128)

    path = os.path.join(OUTPUT_DIR, "Kisan_SAMS_Springer_Format.docx")
    doc.save(path)
    print(f"✅ Springer format saved: {path}")


if __name__ == "__main__":
    make_ieee()
    make_springer()
    print(f"\n📁 Both files saved in: {OUTPUT_DIR}")
