import spacy
import re
from datetime import datetime

nlp = spacy.load(r'C:\Users\BGEUT\Desktop\model\model-last')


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


test_text = "AVIVA DOORS Invoice No . TI-113/19 - 20 Date 05-04-2019 SIDDHARTH REAL VENTURES LLP . GSTIN No . 27ACMFS9508B1ZX Grand Total 33,800.00"

doc = nlp(test_text)

for ent in doc.ents:
    valid = validate_entity(ent.label_, ent.text)
    status = "OK" if valid else "FLAG FOR REVIEW"
    print(f"{ent.label_}: {ent.text} — {status}")
