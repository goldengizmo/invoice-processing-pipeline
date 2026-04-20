import time
import os
import pytesseract
import pdfplumber
from pdf2image import convert_from_path
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler
import spacy
import sqlite3
import re

pytesseract.pytesseract.tesseract_cmd = r'C:\Program Files\Tesseract-OCR\tesseract.exe'
poppler_path = r'C:\Users\BGEUT\Desktop\poppler-25.12.0\Library\bin'

nlp = spacy.load(r'C:\Users\BGEUT\Desktop\model\model-last')

incoming = r'C:\Users\BGEUT\Desktop\incoming'
processed = r'C:\Users\BGEUT\Desktop\processed'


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
        cursor.execute(
            "SELECT * FROM suppliers WHERE UPPER(name) = ?", (clean,))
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
        print("No text layer found, running OCR...")
        images = convert_from_path(pdf_path, poppler_path=poppler_path)
        text = ' '.join(pytesseract.image_to_string(img) for img in images)

    return text


def process_invoice(text):
    doc = nlp(text)
    results = []
    for ent in doc.ents:
        db_status = check_database(ent.label_, ent.text)
        results.append({
            'label': ent.label_,
            'text': ent.text,
            'db_status': db_status
        })
    return results


class InvoiceHandler(FileSystemEventHandler):
    def on_created(self, event):
        if event.src_path.endswith('.pdf'):
            print(f"New file detected: {event.src_path}")
            time.sleep(1)

            text = extract_text_from_pdf(event.src_path)
            print(f"Extracted text preview: {text[:200]}")

            results = process_invoice(text)

            filename = os.path.basename(event.src_path).replace('.pdf', '.txt')
            output_path = os.path.join(processed, filename)

            with open(output_path, 'w') as f:
                for r in results:
                    if r['db_status']:
                        f.write(
                            f"{r['label']}: {r['text']} — {r['db_status']}\n")
                    else:
                        f.write(f"{r['label']}: {r['text']}\n")

            print(f"Processed and saved to {output_path}")


observer = Observer()
observer.schedule(InvoiceHandler(), incoming, recursive=False)
observer.start()

print("Watching for new invoices...")

try:
    while True:
        time.sleep(1)
except KeyboardInterrupt:
    observer.stop()

observer.join()
