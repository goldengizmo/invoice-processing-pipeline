import pandas as pd
import os

layout1_path = r'C:\Users\BGEUT\Desktop\IOB\Layout1'

all_dataframes = []

for file in os.listdir(layout1_path):
    if file.endswith('.csv'):
        full_path = os.path.join(layout1_path, file)
        df = pd.read_csv(full_path)
        all_dataframes.append(df)

layout1_data = pd.concat(all_dataframes, ignore_index=True)
print(layout1_data.shape)
print(layout1_data.columns)
layout1_data = layout1_data.drop(columns=['Col0'])
print(layout1_data.shape)
print(layout1_data['Tag'].value_counts())
valid_tags = layout1_data[~layout1_data['Tag'].isin(
    ['56', 'E', '0', '29', '18'])]
print(valid_tags.shape)
layout1_data = valid_tags
print(layout1_data['Tag'].value_counts())
layout1_data.to_csv('C:/Users/BGEUT/Desktop/layout1_cleaned.csv', index=False)
