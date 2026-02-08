module top(
    input clk,
    input RsRx,          // USB-UART RX
    output RsTx,         // USB-UART TX
    input [15:0] sw,     // Switchler
    output reg [15:0] led // LEDler
);

    wire [7:0] rx_byte;
    wire new_data;
    reg tx_trigger = 0;
    reg [7:0] tx_byte;
    wire tx_active;

    // UART Modülünü Çağır
    uart uart_inst (
        .clk(clk),
        .RxD(RsRx),
        .tx_start(tx_trigger),
        .tx_data(tx_byte),
        .TxD(RsTx),
        .rx_data(rx_byte),
        .new_data_ready(new_data),
        .tx_busy(tx_active)
    );

    // Komut Tamponu (Buffer)
    reg [7:0] buffer [0:15]; // 16 karakterlik hafıza
    reg [3:0] buf_index = 0;

    always @(posedge clk) begin
        tx_trigger <= 0; // Trigger'ı varsayılan olarak 0 yap

        if (new_data) begin
            // 1. ECHO: Gelen karakteri geri yolla (görsel teyit için)
            tx_byte <= rx_byte;
            tx_trigger <= 1;

            // 2. BUFFER: Enter (0x0D) gelene kadar kaydet
            if (rx_byte == 8'h0D) begin // Enter tuşu
                // Komut Kontrolü: "LED1 ON"
                if (buffer[0]=="L" && buffer[1]=="E" && buffer[2]=="D" && 
                    buffer[3]=="1" && buffer[4]==" " && buffer[5]=="O" && buffer[6]=="N") begin
                    led[0] <= 1;
                end
                // Komut Kontrolü: "LED1 OFF"
                else if (buffer[0]=="L" && buffer[1]=="E" && buffer[2]=="D" && 
                         buffer[3]=="1" && buffer[4]==" " && buffer[5]=="O" && 
                         buffer[6]=="F" && buffer[7]=="F") begin
                    led[0] <= 0;
                end
                // Komut Kontrolü: "READ SW" - Tüm switch'leri tüm LED'lere kopyala
                else if (buffer[0]=="R" && buffer[1]=="E" && buffer[2]=="A" && buffer[3]=="D") begin
                    led <= sw; // Switch 0 → LED 0, Switch 1 → LED 1, vs.
                end
                
                buf_index <= 0; // Buffer'ı sıfırla
            end 
            else begin
                buffer[buf_index] <= rx_byte;
                buf_index <= buf_index + 1;
            end
        end
    end
endmodule