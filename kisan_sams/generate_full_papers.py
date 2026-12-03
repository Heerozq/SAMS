import os
from docx import Document
from docx.shared import Pt, Inches, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

MD_FILE_PATH = r"C:\Users\Admin\.gemini\antigravity\brain\6c11664c-4a17-42f9-90b4-7fa88253e88e\paper_draft.md"
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "research_paper")
os.makedirs(OUTPUT_DIR, exist_ok=True)

TITLE = "Kisan SAMS: An AI and IoT-Enabled Mobile Platform for Smart Farm Management with Offline-First Multi-Lingual Support"
AUTHORS = "Author Name¹, Co-Author Name²"
AFFILIATIONS = "¹Department of Computer Science, University Name, City, Country\n²Department of Information Technology, University Name, City, Country"
EMAILS = "author@email.com, coauthor@email.com"
KEYWORDS = "Smart Agriculture, IoT, Flutter, Generative AI, Offline-First Architecture, Multi-Lingual Localization, Farm Management"

def inject_author_block_ieee(doc):
    title_para = doc.add_paragraph()
    title_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title_para.paragraph_format.space_after = Pt(12)
    run = title_para.add_run(TITLE)
    run.bold = True
    run.font.size = Pt(24)
    run.font.name = 'Times New Roman'

    auth_para = doc.add_paragraph()
    auth_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = auth_para.add_run(AUTHORS)
    run.font.size = Pt(11)

    aff_para = doc.add_paragraph()
    aff_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = aff_para.add_run(AFFILIATIONS)
    run.font.size = Pt(9)
    run.italic = True

    email_para = doc.add_paragraph()
    email_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    email_para.paragraph_format.space_after = Pt(16)
    run = email_para.add_run(EMAILS)
    run.font.size = Pt(9)

def inject_author_block_springer(doc):
    title_para = doc.add_paragraph()
    title_para.paragraph_format.space_after = Pt(18)
    run = title_para.add_run(TITLE)
    run.bold = True
    run.font.size = Pt(14)
    run.font.name = 'Times New Roman'

    auth_para = doc.add_paragraph()
    run = auth_para.add_run(AUTHORS)
    run.font.size = Pt(11)

    aff_para = doc.add_paragraph()
    run = aff_para.add_run(AFFILIATIONS)
    run.font.size = Pt(9)
    run.italic = True

    email_para = doc.add_paragraph()
    email_para.paragraph_format.space_after = Pt(20)
    run = email_para.add_run(EMAILS)
    run.font.size = Pt(9)
    run.font.color.rgb = RGBColor(0, 0, 180)

def parse_and_write(doc, is_ieee):
    with open(MD_FILE_PATH, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    in_mermaid = False
    in_abstract = False
    
    for raw_line in lines:
        line = raw_line.strip()
        
        # Skip title line as we inject our own
        if line.startswith("# Kisan SAMS"): continue
        
        # Handle Mermaid code blocks
        if line.startswith("```mermaid"):
            in_mermaid = True
            para = doc.add_paragraph()
            para.alignment = WD_ALIGN_PARAGRAPH.CENTER
            run = para.add_run("\n[Diagram Placeholder - Insert Image Here]\n")
            run.font.color.rgb = RGBColor(255, 0, 0)
            continue
        if in_mermaid and line.startswith("```"):
            in_mermaid = False
            continue
        if in_mermaid: continue
            
        if not line: continue
        
        # Handle Headings
        if line.startswith("## "):
            heading_text = line.replace("## ", "").replace("*", "")
            if heading_text.lower() == "abstract":
                in_abstract = True
                para = doc.add_paragraph()
                if is_ieee:
                    para.alignment = WD_ALIGN_PARAGRAPH.CENTER
                    run = para.add_run("Abstract")
                    run.bold = True
                    run.italic = True
                    run.font.size = Pt(9)
                else:
                    run = para.add_run("Abstract.")
                    run.bold = True
                    run.font.size = Pt(10)
                continue
                
            in_abstract = False
            # If not abstract, add section heading
            if "References" in heading_text:
                if is_ieee:
                    # add keywords before references or intro? Let's assume keywords belong after abstract
                    pass
            
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(12)
            p.paragraph_format.space_after = Pt(6)
            run = p.add_run(heading_text)
            if is_ieee:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
                run.font.size = Pt(10)
                run.font.all_caps = True
                run.bold = False
            else:
                p.alignment = WD_ALIGN_PARAGRAPH.LEFT
                run.font.size = Pt(12)
                run.bold = True
            run.font.name = 'Times New Roman'
            continue
            
        if line.startswith("### "):
            heading_text = line.replace("### ", "").replace("*", "")
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(10)
            p.paragraph_format.space_after = Pt(4)
            run = p.add_run(heading_text)
            if is_ieee:
                run.font.size = Pt(10)
                run.italic = True
            else:
                run.font.size = Pt(10)
                run.bold = True
            run.font.name = 'Times New Roman'
            continue

        # Clean bold asterisks for simplicity in word
        text = line.replace("**", "").replace("*", "")
        
        # Handle normal text
        para = doc.add_paragraph()
        if in_abstract:
            para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
            run = para.add_run(text)
            if is_ieee:
                run.italic = True
                run.font.size = Pt(9)
            else:
                run.font.size = Pt(10)
        else:
            para.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
            if not text.startswith("["): # don't indent references
                if is_ieee:
                    para.paragraph_format.first_line_indent = Inches(0.2)
                else:
                    para.paragraph_format.first_line_indent = Cm(0.5)
            
            run = para.add_run(text)
            run.font.size = Pt(10)
            
        run.font.name = 'Times New Roman'
        
        # Inject Keywords after Abstract
        if in_abstract:
            # abstract is multiple paragraphs in markdown, let's just make sure keywords are injected. 
            # Actually, looking at the draft, abstract is one single paragraph!
            if not is_ieee:
                kw_p = doc.add_paragraph()
                kw_p.paragraph_format.space_before = Pt(6)
                r1 = kw_p.add_run("Keywords: ")
                r1.bold = True
                r1.font.size = Pt(10)
                r2 = kw_p.add_run(KEYWORDS)
                r2.font.size = Pt(10)
            else:
                kw_p = doc.add_paragraph()
                kw_p.paragraph_format.space_before = Pt(6)
                r1 = kw_p.add_run("Keywords—")
                r1.bold = True
                r1.italic = True
                r1.font.size = Pt(9)
                r2 = kw_p.add_run(KEYWORDS)
                r2.italic = True
                r2.font.size = Pt(9)
            in_abstract = False

def create_ieee():
    doc = Document()
    section = doc.sections[0]
    section.page_width = Inches(8.5)
    section.page_height = Inches(11)
    section.top_margin = Inches(0.75)
    section.bottom_margin = Inches(1.0)
    section.left_margin = Inches(0.625)
    section.right_margin = Inches(0.625)

    sectPr = section._sectPr
    cols = OxmlElement('w:cols')
    cols.set(qn('w:num'), '2')
    cols.set(qn('w:space'), '360')
    sectPr.append(cols)

    inject_author_block_ieee(doc)
    parse_and_write(doc, True)
    
    doc.save(os.path.join(OUTPUT_DIR, "Kisan_SAMS_IEEE_Format.docx"))

def create_springer():
    doc = Document()
    section = doc.sections[0]
    section.page_width = Cm(21.0)
    section.page_height = Cm(29.7)
    section.top_margin = Cm(4.75)
    section.bottom_margin = Cm(5.68)
    section.left_margin = Cm(4.68)
    section.right_margin = Cm(4.48)

    inject_author_block_springer(doc)
    parse_and_write(doc, False)
    
    doc.save(os.path.join(OUTPUT_DIR, "Kisan_SAMS_Springer_Format.docx"))

print("Generating docs...")
create_ieee()
create_springer()
print("Generation complete!")
