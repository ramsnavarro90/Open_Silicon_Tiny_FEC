
module decoder_fsm (
    input  logic              clk,    // System clock
    input  logic              rst_n,  // System reset, active low
    input  logic              dsi,    // Decoder shift input
    output logic              en,     // Enable signal for data buffer
    output logic              dso,    // Decoder shift output
    output logic [2:0]        sel     // Data output select for mux
  );

  typedef enum logic [1:0] {
    ST_IDLE       = 2'd0,
    ST_SHIFT_IN   = 2'd1,
    ST_DECODE     = 2'd2,
    ST_SHIFT_OUT  = 2'd3
  } state_t;

  state_t state, next_state;
  logic [2:0] shf_cnt;

  // State transition logic
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      state <= ST_IDLE;
    else
      state <= next_state;
  end

  // Next state logic
  always_comb begin
    next_state = state;

    case(state)
      ST_IDLE: begin
        if(dsi)
          next_state = ST_SHIFT_IN;
      end
      ST_SHIFT_IN: begin
        if(shf_cnt == 3'd6)
          next_state = ST_DECODE;
      end
      ST_DECODE: begin
        next_state = ST_SHIFT_OUT;
      end
      ST_SHIFT_OUT: begin
        if(sel == 3'd4)
          next_state = ST_IDLE;
      end
    endcase

  end

  // Output logic
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      en         <= 1'b0;
      dso        <= 1'b0;
      sel        <= 3'b0;
    end else begin
      case(state)
        ST_IDLE: begin
          dso     <= 1'b0;
          sel     <= 3'b0;
          if(dsi) begin
            shf_cnt <= shf_cnt + 1'b1;
            en      <= 1'b1;
          end
          else begin
            shf_cnt <= 3'b0;
            en      <= 1'b0;
          end
        end
        ST_SHIFT_IN: begin
          shf_cnt <= shf_cnt + 1'b1;
          if(shf_cnt == 3'd6)
            en      <= 1'b0;
          else
            en      <= 1'b1;
        end
        ST_DECODE: begin
          dso     <= 1'b1;
          shf_cnt <= 3'b0;
          sel     <= 3'b1;
        end
        ST_SHIFT_OUT: begin
          
          if(sel == 3'd5) begin
            dso <= 1'b0;
            sel <= 3'b0;
          end
          begin
            dso <= dso;
            sel <= sel + 1'b1;
          end

        end
      endcase
    end
  end

endmodule