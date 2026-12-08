import serial
from time import sleep
number = 0
con = serial.Serial('COM4',9600,timeout=1)
def send():
    con.write(bytes(str(number), "ascii"))

def rcv():
     msg = con.read() 
     #print(con.read().decode("ascii"))
     print ("received " + str("".join( chr(x) for x in msg)))
     #print(msg)
def mainloop():
     while con.isOpen:          
          #entry = input("Enter a message: ")
          send()
          sleep(.1)
          rcv()
     
        
if __name__ == '__main__':
   mainloop()

