from fastapi import FastAPI, UploadFile, File
import pytesseract
import pdfplumber
from pdf2image import convert_from_path
import spacy
import sqlite3
import re
import tempfile
import os

app = FastAPI()

pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'
poppler_path = r'C:\Users\BGEUT\Desktop\poppler-25.12.0\Library\bin'

nlp = spacy.load(r'C:\Users\BGEUT\Desktop\model\model-last')

def normalize(text):
    text = text.strip()
    text = re.sub(r'[^\w\s]', '', text)
    text = ' '.join(text.split())
    return text.upper()

def check_database(label, text):
    clean = normalize(text)
    conn = sqlite3.connect('C:/Users/BGEUT/Desktop/invoice_db.sqlite')
    cursor = conn.cursor()
    if label == 'SUPP_N':
        cursor.execute("SELECT * FROM suppliers WHERE UPPER(name) = ?", (clean,))
        result = cursor.fetchone()
        conn.close()
        return "VERIFIED IN DB" if result else "NOT IN DB - FLAG"
    elif label == 'BUY_N':
        cursor.execute("SELECT * FROM buyers WHERE UPPER(name) = ?", (clean,))
        result = cursor.fetchone()
        conn.close()
        return "VERIFIED IN DB" if result else "NOT IN DB - FLAG"
    conn.close()
    return None

def extract_text_from_pdf(pdf_path):
    with pdfplumber.open(pdf_path) as pdf:
        text = ' '.join(page.extract_text() or '' for page in pdf.pages)
    if not text.strip():
        images = convert_from_path(pdf_path, poppler_path=poppler_path)
        text = ' '.join(pytesseract.image_to_string(img) for img in images)
    return text

@app.post("/process")
async def process_invoice(file: UploadFile = File(...)):
    with tempfile.NamedTemporaryFile(delete=False, suffix='.pdf') as tmp:
        tmp.write(await file.read())
        tmp_path = tmp.name

    text = extract_text_from_pdf(tmp_path)
    os.unlink(tmp_path)

    doc = nlp(text)
    results = []
    for ent in doc.ents:
        db_status = check_database(ent.label_, ent.text)
        results.append({
            'label': ent.label_,
            'text': ent.text,
            'db_status': db_status
        })

    return {'extracted_entities': results}