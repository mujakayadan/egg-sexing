import os
import openpyxl
import numpy as np
import pandas as pd
from matplotlib import pyplot as plt
from sklearn.cluster import KMeans

sex = []
male = []
female = []
def main():
    index = 1
    wb = openpyxl.load_workbook('Eccentricity.xlsx', 'r', data_only=True)
    ws = wb.active

    for row in ws.iter_rows(min_row=2, min_col = 10, max_col=10, max_row=1051, values_only=True):
        row = str(row)
        row = row.replace(',','')
        row = row.replace('(','')
        row = row.replace(')','')
        row = int(row)
        if row == 1:
            male.append(index)
        elif row == 0:
            female.append(index)
        sex.append(row)
        print(str(row))
        index = index+1
#end main
#######################################################################################################################

if __name__ == "__main__":
    main()
    input("Press enter to exit ;)")
