import os
import openpyxl

arrOfSI = []
arrOfSex = []
eccentricity = 4
realSex = 10

def main():
    index = 1
    th = 0.5
    counter = 0
    sex = 0
    numberOfUnhatched = 0
    numberOfMales = 0
    numberOfFemales = 0
    correct = 0
    highest = 0
    rate = 0
    maxth = 0
    wb = openpyxl.load_workbook('Eccentricity.xlsx', 'r', data_only=True)
    ws = wb.active

    for row in ws.iter_rows(min_row=2,
                            min_col = eccentricity, max_col=eccentricity,
                            max_row=1051, values_only=True):
        row = str(row)
        row = row.replace(',','')
        row = row.replace('(','')
        row = row.replace(')','')        
        row = float(row)
        arrOfSI.append(row)
    for row in ws.iter_rows(min_row=2,
                            min_col = realSex, max_col=realSex,
                            max_row=1051, values_only=True):
        row = str(row)
        row = row.replace(',','')
        row = row.replace('(','')
        row = row.replace(')','')        
        row = int(row)
        arrOfSex.append(row)
        
    while(th <= 1):
        for i in range(1050):
            if (arrOfSI[i]>th and arrOfSex[i] != 2):
                sex = 1
                if (sex == arrOfSex[i]):
                    correct+=1
                numberOfMales +=1
                print(str(i+1) + "  " +str(arrOfSI[i]) + "  " + str(arrOfSex[i]) + "  " +str(th) + "\n" )
##            elif(arrOfSI[i]<th and arrOfSex[i] != 2):
##                sex = 0
##                if (sex == arrOfSex[i]):
##                    correct+=1
##                numberOfFemales +=1
            elif(arrOfSex[i] == 2):
                numberOfUnhatched+=1
                print("Unhateched Egg, " + str(i+1)+"\n")
            else:
                sex = 3
        if(numberOfMales != 0):
            rate = correct / numberOfMales
        if( rate > highest):
            highest = rate
            maxth = th
#        print("total unhatched = " + str(numberOfUnhatched))
#        print("total male = " + str(numberOfMales))        
        numberOfUnhatched = 0
        numberOfMales = 0
        numberOfFemales = 0
        correct = 0
        th+=0.01
    print("highest = " + str(highest))
    print("Threshold = " + str(maxth))
#end main



        

#######################################################################################################################
if __name__ == "__main__":
    main()
    input("Press enter to exit ;)")
