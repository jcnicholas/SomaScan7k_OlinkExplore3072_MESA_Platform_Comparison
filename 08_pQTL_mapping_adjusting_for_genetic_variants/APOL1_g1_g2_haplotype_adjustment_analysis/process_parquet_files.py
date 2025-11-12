import argparse
import pandas as pd
import pyarrow.parquet as pq

# Function to convert Parquet to TXT
def parquet_to_txt(parquet_file, txt_file):
    df = pq.read_table(parquet_file).to_pandas()
    df.to_csv(txt_file, sep='\t', index=False)

def main():
    parser = argparse.ArgumentParser(description='Convert Parquet to TXT')
    parser.add_argument('input_parquet', help='Input Parquet file path')
    parser.add_argument('output_txt', help='Output TXT file path')

    args = parser.parse_args()

    parquet_to_txt(args.input_parquet, args.output_txt)

if __name__ == "__main__":
    main()