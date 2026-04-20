import pandas as pd
import os

base_path = r'C:\Users\BGEUT\Desktop\IOB'

for layout_num in range(1, 5):
    layout_path = os.path.join(base_path, f'Layout{layout_num}')

    all_dataframes = []

    for file in os.listdir(layout_path):
        if file.endswith('.csv'):
            full_path = os.path.join(layout_path, file)
            df = pd.read_csv(full_path)
            df = df.iloc[:, :2]
            df.columns = ['Text', 'Tag']
            all_dataframes.append(df)

    layout_data = pd.concat(all_dataframes, ignore_index=True)
    layout_data = layout_data[~layout_data['Tag'].isin(
        ['56', 'E', '0', '29', '18'])]
    layout_data = layout_data[~layout_data['Text'].str.contains(
        '#NAME?', na=False)]

    output_file = f'C:/Users/BGEUT/Desktop/layout{layout_num}_cleaned.csv'
    layout_data.to_csv(output_file, index=False)

    print(f"Layout{layout_num} saved: {layout_data.shape}")
