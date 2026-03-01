module hex2physical(
    input logic [4:0] hex,
    output logic [7:0] cathodes // 0 means ON. Array is as follows [ DP, G, F, E, D, C, B, A]
);

always_comb begin: hex2ph_comb

    if (hex[4]) begin
        cathodes = 8'b1111_1111; //Blank - FF
    end else begin
        case (hex[3:0])
            4'h0: cathodes = 8'b1100_0000; // 0 - C0
            4'h1: cathodes = 8'b1111_1001; // 1 - F9
            4'h2: cathodes = 8'b1010_0100; // 2 - A4
            4'h3: cathodes = 8'b1011_0000; // 3 - B0
            4'h4: cathodes = 8'b1001_1001; // 4 - 99
            4'h5: cathodes = 8'b1001_0010; // 5 - 92
            4'h6: cathodes = 8'b1000_0010; // 6 - 82
            4'h7: cathodes = 8'b1111_1000; // 7 - F8
            4'h8: cathodes = 8'b1000_0000; // 8 - 80
            4'h9: cathodes = 8'b1001_0000; // 9 - 90
            4'hA: cathodes = 8'b1000_1000; // A - 88
            4'hB: cathodes = 8'b1000_0011; // b - 83
            4'hC: cathodes = 8'b1100_0110; // C - C6
            4'hD: cathodes = 8'b1010_0001; // d - A1
            4'hE: cathodes = 8'b1000_0110; // E - 86
            4'hF: cathodes = 8'b1000_1110; // F - 8E
            default: cathodes = 8'b0011_1111; // -. for Error - 3F
        endcase
    end
end


endmodule