"""
FPGA UART Test Script
Basys 3 FPGA kartı ile seri port üzerinden komut gönderme aracı
"""

import serial
import time

# Konfigürasyon
COM_PORT = 'COM3'  # Windows: COM3, Linux: /dev/ttyUSB0, Mac: /dev/cu.usbserial
BAUD_RATE = 9600

def send_command(ser, command):
    """FPGA'ya komut gönder"""
    print(f"→ {command}")
    ser.write((command + '\r').encode())
    time.sleep(0.1)

def main():
    try:
        # Serial port bağlantısı
        ser = serial.Serial(COM_PORT, BAUD_RATE, timeout=1)
        print(f"✓ Bağlandı: {COM_PORT} @ {BAUD_RATE} baud\n")
        time.sleep(2)
        
        # Menü
        while True:
            print("\n" + "─" * 40)
            print("1. LED1 ON")
            print("2. LED1 OFF")
            print("3. READ SW")
            print("0. Çıkış")
            print("─" * 40)
            
            choice = input("Seçim: ").strip()
            
            if choice == '1':
                send_command(ser, "LED1 ON")
            elif choice == '2':
                send_command(ser, "LED1 OFF")
            elif choice == '3':
                send_command(ser, "READ SW")
            elif choice == '0':
                break
            else:
                print("Geçersiz seçim!")
        
        ser.close()
        print("\n✓ Bağlantı kapatıldı")
        
    except serial.SerialException as e:
        print(f"✗ Hata: {e}")
        print("Kontrol: COM port doğru mu? FPGA bağlı mı?")
    except KeyboardInterrupt:
        print("\n\n✓ Program durduruldu")

if __name__ == "__main__":
    main()