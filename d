import spacy
import sqlite3
import re
from datetime import datetime

nlp = spacy.load(r'C:\Users\BGEUT\Desktop\model\model-last')
conn = sqlite3.connect('C:/Users/BGEUT/Desktop/invoice_db.sqlite')
cursor = conn.cursor()


def normalize(text):
    text = text.strip()
    text = re.sub(r'[^\w\s]', '', text)
    text = ' '.join(text.split())
    return text.upper()


def validate_entity(label, text):
    if label == 'INV_NO':
        return bool(re.search(r'[A-Za-z0-9]', text))
    elif label == 'INV_DT':
        try:
            datetime.strptime(text, '%d-%m-%Y')
            return True
        except:
            return False
    elif label == 'GT_AMT':
        return bool(re.search(r'\d+', text))
    elif label in ['SUPP_N', 'BUY_N']:
        return len(text.strip()) >= 2
    else:
        return True


def check_database(label, text):
    clean = normalize(text)
    if label == 'SUPP_N':
        cursor.execute("SELECT * FROM suppliers WHERE name = ?", (text,))
        result = cursor.fetchone()
        return "VERIFIED IN DB" if result else "NOT IN DB - FLAG"
    elif label == 'BUY_N':
        cursor.execute("SELECT * FROM buyers WHERE name = ?", (text,))
        result = cursor.fetchone()
        return "VERIFIED IN DB" if result else "NOT IN DB - FLAG"
    else:
        return None


test_text = "AVIVA DOORS Invoice No . TI-113/19 - 20 Date 05-04-2019 SIDDHARTH REAL VENTURES LLP . GSTIN No . 27ACMFS9508B1ZX Grand Total 33,800.00"

doc = nlp(test_text)

for ent in doc.ents:
    valid = validate_entity(ent.label_, ent.text)
    status = "OK" if valid else "FLAG FOR REVIEW"
    db_status = check_database(ent.label_, ent.text)
    if db_status:
        print(f"{ent.label_}: {ent.text} — {status} — {db_status}")
    else:
        print(f"{ent.label_}: {ent.text} — {status}")

conn.close()
