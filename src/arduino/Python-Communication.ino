int incomingsexinfo;
void setup() {
pinMode(LED_BUILTIN, OUTPUT);
Serial.begin(9600);
while(!Serial){;}
}

void loop(){    
    while(Serial.available()){  
    incomingsexinfo = Serial.read();
    //delay(100);
    //Serial.write(incomingsexinfo);
    if (incomingsexinfo == 48){ //48 0'a karşılık gelir ve dişi
          digitalWrite(LED_BUILTIN, HIGH);   
          delay(1000);                      
          digitalWrite(LED_BUILTIN, LOW);    
          delay(1000);                 
    }
    else if(incomingsexinfo == 49){ //49 1'e karşılık gelir ve dişi
      digitalWrite(LED_BUILTIN, HIGH);   
          delay(200);                      
          digitalWrite(LED_BUILTIN, LOW);    
          delay(200); 
    }
    }
                      
  }

  
     
  
