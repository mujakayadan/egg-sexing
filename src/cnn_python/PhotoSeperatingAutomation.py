import os
import openpyxl
from shutil import copyfile

photoLoc = os.getcwd()+ "/BW" 
maleLoc = os.getcwd() + "/training_images" + "/Male"
femaleLoc = os.getcwd() + "/training_images" + "/Female"
sex = []
def main():
    index = 1
    if not checkIfNecessaryPathsAndFilesExist():
        return
    wb = openpyxl.load_workbook('Analysis.xlsx', 'r', data_only=True)
    ws = wb.active

    for row in ws.iter_rows(min_row=2, min_col = 10, max_col=10, max_row=1051, values_only=True):
        row = str(row)
        row = row.replace(',','')
        row = row.replace('(','')
        row = row.replace(')','')
        row = int(row)
        sex.append(row)
        print(str(row))

    for i in sex:    
        if i == 1:
            copyfile(photoLoc+"/"+str(index)+".jpg",maleLoc+"/"+str(index)+".jpg")
        elif i == 0:
            copyfile(photoLoc+"/"+str(index)+".jpg",femaleLoc+"/"+str(index)+".jpg")
        index = index+1
#end main

#######################################################################################################################
def checkIfNecessaryPathsAndFilesExist():
    if not os.path.exists(photoLoc):
        print('')
        print('ERROR: File of photos "' + photoLoc + '" does not seem to exist')
        print('')
        return False
    # end if

    if not os.path.exists(maleLoc):
        print('ERROR: File of males "' + maleLoc + '" does not seem to exist')
        return False
    # end if

    if not os.path.exists(femaleLoc):
        print('ERROR: file of females "' + femaleLoc + '" does not seem to exist')
        return False
    # end if

    return True
# end function
#######################################################################################################################
if __name__ == "__main__":
    main()
    input("Press enter to exit ;)")
