module top_module(
    input clk,
    input reset,
    input ena,
    output pm,
    output [7:0] hh,
    output [7:0] mm,
    output [7:0] ss
);

    reg pm_r;
    reg [3:0] ss_ones, ss_tens;
    reg [3:0] mm_ones, mm_tens;
    reg [3:0] hh_ones, hh_tens;

    // Rollover enable signals
    wire ss_rollover = (ss_tens == 4'd5) && (ss_ones == 4'd9);
    wire mm_rollover = (mm_tens == 4'd5) && (mm_ones == 4'd9);
    wire hh_11_to_12 = (hh_tens == 4'd1) && (hh_ones == 4'd1);
    wire hh_12_to_01 = (hh_tens == 4'd1) && (hh_ones == 4'd2);

    // Seconds counter (00 to 59)
    always @(posedge clk) begin
        if (reset) begin
            ss_ones <= 4'd0;
            ss_tens <= 4'd0;
        end else if (ena) begin
            if (ss_ones == 4'd9) begin
                ss_ones <= 4'd0;
                if (ss_tens == 4'd5)
                    ss_tens <= 4'd0;
                else
                    ss_tens <= ss_tens + 4'd1;
            end else begin
                ss_ones <= ss_ones + 4'd1;
            end
        end
    end

    // Minutes counter (00 to 59)
    always @(posedge clk) begin
        if (reset) begin
            mm_ones <= 4'd0;
            mm_tens <= 4'd0;
        end else if (ena && ss_rollover) begin
            if (mm_ones == 4'd9) begin
                mm_ones <= 4'd0;
                if (mm_tens == 4'd5)
                    mm_tens <= 4'd0;
                else
                    mm_tens <= mm_tens + 4'd1;
            end else begin
                mm_ones <= mm_ones + 4'd1;
            end
        end
    end

    // Hours counter (01 to 12, resets to 12)
    always @(posedge clk) begin
        if (reset) begin
            hh_tens <= 4'd1;
            hh_ones <= 4'd2;
        end else if (ena && ss_rollover && mm_rollover) begin
            if (hh_12_to_01) begin
                hh_tens <= 4'd0;
                hh_ones <= 4'd1;
            end else if (hh_ones == 4'd9) begin
                hh_tens <= 4'd1;
                hh_ones <= 4'd0;
            end else begin
                hh_ones <= hh_ones + 4'd1;
            end
        end
    end

    // AM/PM indicator (toggles when transitioning from 11:59:59 to 12:00:00)
    always @(posedge clk) begin
        if (reset) begin
            pm_r <= 1'b0;
        end else if (ena && ss_rollover && mm_rollover && hh_11_to_12) begin
            pm_r <= ~pm_r;
        end
    end

    assign ss = {ss_tens, ss_ones};
    assign mm = {mm_tens, mm_ones};
    assign hh = {hh_tens, hh_ones};
    assign pm = pm_r;

endmodule
