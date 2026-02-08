module uart (
    input clk,              // 100 MHz Clock
    input RxD,              // Bilgisayardan gelen veri (USB-RS232)
    input tx_start,         // Gönderme işlemini başlat sinyali
    input [7:0] tx_data,    // Gönderilecek veri
    output reg TxD,         // Bilgisayara giden veri
    output reg [7:0] rx_data, // Okunan veri
    output reg new_data_ready, // Yeni veri geldi sinyali
    output wire tx_busy     // Gönderim meşgul sinyali
);

    // Baud Rate Ayarı (100MHz / 9600)
    parameter CLK_PER_BIT = 10416;
    
    // --- RECEIVER (ALICI) ---
    reg [13:0] rx_clk_count = 0;
    reg [3:0] rx_bit_index = 0;
    reg [2:0] rx_state = 0; // 0:Idle, 1:Start, 2:Data, 3:Stop
    
    always @(posedge clk) begin
        case (rx_state)
            0: begin // IDLE
                new_data_ready <= 0;
                rx_clk_count <= 0;
                rx_bit_index <= 0;
                if (RxD == 0) rx_state <= 1; // Start bit detected
            end
            1: begin // START BIT CHECK
                if (rx_clk_count == CLK_PER_BIT/2) begin
                    if (RxD == 0) begin
                        rx_clk_count <= 0;
                        rx_state <= 2;
                    end else rx_state <= 0;
                end else rx_clk_count <= rx_clk_count + 1;
            end
            2: begin // DATA BITS
                if (rx_clk_count == CLK_PER_BIT) begin
                    rx_clk_count <= 0;
                    rx_data[rx_bit_index] <= RxD;
                    if (rx_bit_index == 7) rx_state <= 3;
                    else rx_bit_index <= rx_bit_index + 1;
                end else rx_clk_count <= rx_clk_count + 1;
            end
            3: begin // STOP BIT
                if (rx_clk_count == CLK_PER_BIT) begin
                    new_data_ready <= 1;
                    rx_state <= 0;
                end else rx_clk_count <= rx_clk_count + 1;
            end
        endcase
    end

    // --- TRANSMITTER (VERİCİ) ---
    reg [13:0] tx_clk_count = 0;
    reg [3:0] tx_bit_index = 0;
    reg [7:0] tx_shift_reg = 0;
    reg [1:0] tx_state = 0; // 0:Idle, 1:Start, 2:Data, 3:Stop
    
    assign tx_busy = (tx_state != 0);

    always @(posedge clk) begin
        case (tx_state)
            0: begin // IDLE
                TxD <= 1;
                tx_clk_count <= 0;
                tx_bit_index <= 0;
                if (tx_start) begin
                    tx_shift_reg <= tx_data;
                    tx_state <= 1;
                end
            end
            1: begin // START BIT
                TxD <= 0;
                if (tx_clk_count == CLK_PER_BIT) begin
                    tx_clk_count <= 0;
                    tx_state <= 2;
                end else tx_clk_count <= tx_clk_count + 1;
            end
            2: begin // DATA BITS
                TxD <= tx_shift_reg[tx_bit_index];
                if (tx_clk_count == CLK_PER_BIT) begin
                    tx_clk_count <= 0;
                    if (tx_bit_index == 7) tx_state <= 3;
                    else tx_bit_index <= tx_bit_index + 1;
                end else tx_clk_count <= tx_clk_count + 1;
            end
            3: begin // STOP BIT
                TxD <= 1;
                if (tx_clk_count == CLK_PER_BIT) begin
                    tx_state <= 0;
                end else tx_clk_count <= tx_clk_count + 1;
            end
        endcase
    end
endmodule