'''

'''
import os
import openpyxl
import shutil
import random

maleLoc = os.getcwd() + "/training_images" + "/Male"
femaleLoc = os.getcwd() + "/training_images" +  "/Female"
dest = os.getcwd() + "/test_images"

#for fileName in os.listdir(maleLoc):
    #print(fileName)
wb = openpyxl.load_workbook('Analysis.xlsx', read_only=False)
ws = wb["Predictions"]
col_sex = 2
col_number = 1
startRow = 2   
numberList = []
sortedNumbers = []
sexList = []

for i in range (15):
    a = os.listdir(femaleLoc)
    femaleNumber = a[random.randint(0,len(a))]
    numberList.append(femaleNumber)
    #shutil.move(femaleLoc + "/" + femaleNumber , dest)
for i in range (15):
    b = os.listdir(maleLoc)
    maleNumber = b[random.randint(0,len(b))]
    numberList.append(maleNumber)
    #shutil.move(maleLoc + "/" + maleNumber , dest)

for i in range (30):    
    if(numberList[i-1] in a):
        sexList.append("female")
        sortedNumbers.append(numberList[i-1])
    elif(numberList[i-1] in b):
        sexList.append("male")
        sortedNumbers.append(numberList[i-1])
    else:
        pass
for i in range(30):
    sexCell = ws.cell(row = startRow, column= col_sex)
    numCell = ws.cell(row = startRow,column= col_number)
    sexCell.value = sexList[i]
    sortedNumbers[i] = sortedNumbers[i].replace(".jpg","")
    numCell.value = sortedNumbers[i]
    startRow+=1
wb.save('Analysis.xlsx')    
#sexCell = ws.cell(row = startRow,column= col_sex)
#
#
#numCell.value = float(scoreAsAPercent)