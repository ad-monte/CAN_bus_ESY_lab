import data_bus_pkg::*;
import config_pkg::*;

module db_reg_intf #(
	parameter base_addr_type base_addr = 32'h00000000, //= CFG_BADR_SW,
	parameter addr_mask_type addr_mask = 24'h000000, // = CFG_MADR_SW,
	parameter int unsigned n_words = 1,
	parameter logic [n_words-1:0] [31:0] reg_init  = '0


	) (
	input  logic clk,
	input  logic rst,

	input logic [n_words-1:0] [31:0] reg_data_i,
	input logic [n_words-1:0] new_data_i,
	output logic [n_words-1:0] [31:0] reg_data_o, //can be unconnected
	
	output logic reg_read_o, //interrupt
	
	
	DATA_BUS.Slave dslv
	);
//Definitions
	typedef enum { IDLE, ACCESS} ACCESS_STATE;
	//Flip-flip variables
	ACCESS_STATE state_q, state_d;
	logic [31:0] reg_wdata_q, reg_wdata_d;
	logic [31:0] reg_rdata_q, reg_rdata_d;
	logic [n_words-1:0][31:0] reg_data_q, reg_data_d;
	logic [31:0] index;



//Concurrent assignments ooutputs
	assign index = (dslv.addr-base_addr)/4;
	// assign reg_data_o[index] = reg_wdata_q;
	// assign dslv.rdata = reg_rdata_q;

	assign dslv.err = 1'b0;
	assign dslv.conf.base_addr = base_addr;
	assign dslv.conf.addr_mask = addr_mask;
	
	
	assign reg_read_o = !dslv.we & dslv.req; //output created for checking irq. it tells the button that a read is taking place
	
//FSM	
	always_comb begin: mem2dslv_fsm
		reg_wdata_d = reg_wdata_q;
		reg_rdata_d = dslv.rdata;
		reg_data_d = reg_data_o;
		dslv.gnt = 0;
		dslv.rvalid = 0;

		if (|new_data_i) begin
			reg_data_d[new_data_i-1] = reg_data_i[new_data_i-1];
		end
		//state_d = state_q;
        case (state_q)
            IDLE: begin
				dslv.rvalid = 0;
                if(dslv.req) begin
					dslv.gnt = 1'b1;
					state_d  = ACCESS;
					if (dslv.we) begin// write request
						reg_data_d[index] = dslv.wdata;					
					end else begin
						reg_rdata_d = reg_data_d[index];//Assign input to internal read register
					end
					
				end else begin
					dslv.gnt = 1'b0;
					state_d  = IDLE;
				end
            end
            ACCESS: begin			//OUTPUT
				dslv.rvalid = 1'b1;
				if(dslv.req) begin     // successive request
					dslv.gnt = 1'b1;
					state_d  = ACCESS;
					if (dslv.we) begin
						reg_data_d[index] = dslv.wdata;
						//reg_data_o
					end else begin
						reg_rdata_d = reg_data_d[index];//Assign input to internal read register
						//dslv.rdata
					end
				end else begin         // no new request
					dslv.gnt = 1'b0;
					state_d  = IDLE;
				end
            end
		endcase
    end
//FF
	always_ff @(posedge clk) begin: fsm_regs
		if (rst) begin
			state_q <= IDLE;
			reg_wdata_q <= reg_init;
			reg_data_o <= '{default: 32'b0};
			dslv.rdata <= '0;
		end else begin
			state_q <= state_d;
			reg_data_o <= reg_data_d;//replaced reg_wdata_q
			dslv.rdata <= reg_rdata_d; //replaced reg_rdata_q

		end
	end

endmodule