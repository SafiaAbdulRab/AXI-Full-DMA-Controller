module dma #(
parameter address_width = 32,
parameter data_width = 32,
parameter id_width = 4
)(
input wire aclk,
input wire aresetn,
input wire reg_wr_en,
input wire [31:0] reg_addr,
input wire [31:0] reg_wdata,
output reg [31:0] reg_rdata,

output reg [id_width-1:0] m_axi_arid,
output reg [address_width-1:0] m_axi_araddr,
output reg [7:0] m_axi_arlen,
output wire [2:0] m_axi_arsize,
output wire [1:0] m_axi_arburst,
output reg m_axi_arvalid,
input wire m_axi_arready,

input wire [id_width-1:0] m_axi_rid,
input wire [data_width-1:0] m_axi_rdata,
input wire [1:0] m_axi_rresp,
input wire m_axi_rlast,
input wire m_axi_rvalid,
output reg m_axi_rready,

output reg [id_width-1:0] m_axi_awid,
output reg [address_width-1:0] m_axi_awaddr,
output reg [7:0] m_axi_awlen,
output wire [2:0] m_axi_awsize,
output wire [1:0] m_axi_awburst,
output reg m_axi_awvalid,
input wire m_axi_awready,

output reg [data_width-1:0] m_axi_wdata,
output wire [(data_width/8)-1:0] m_axi_wstrb,
output reg m_axi_wlast,
output reg m_axi_wvalid,
input wire m_axi_wready,

input wire [id_width-1:0] m_axi_bid,
input wire [1:0] m_axi_bresp,
input wire m_axi_bvalid,
output reg m_axi_bready,

output wire dma_done_irq
);

reg [31:0] src_addr;
reg [31:0] dst_addr;
reg [31:0] length;
reg [31:0] burst_size;
reg [31:0] control;
reg [31:0] status;

reg [31:0] buffer [0:15];

reg [3:0] write_ptr;
reg [3:0] read_ptr;
reg [2:0] state;

reg [31:0] current_src;
reg [31:0] current_dst;
reg [31:0] remaining;
reg [7:0] burst_len;

localparam idle = 3'd0;
localparam read_addr = 3'd1;
localparam read_data = 3'd2;
localparam write_addr = 3'd3;
localparam write_data = 3'd4;
localparam write_resp = 3'd5;
localparam done = 3'd6;

assign m_axi_arsize = 3'b010;
assign m_axi_arburst = 2'b01;
assign m_axi_awsize = 3'b010;
assign m_axi_awburst = 2'b01;
assign m_axi_wstrb = 4'b1111;
assign dma_done_irq = status[1];

always @(posedge aclk or negedge aresetn) begin
if (!aresetn) begin
src_addr <= 0;
dst_addr <= 0;
length <= 0;
burst_size <= 4;
control <= 0;
end
else begin
if (reg_wr_en) begin
case (reg_addr[7:0])
8'h00: src_addr <= reg_wdata;
8'h04: dst_addr <= reg_wdata;
8'h08: length <= reg_wdata;
8'h0c: burst_size <= reg_wdata;
8'h10: control <= reg_wdata;
endcase
end
else if (state == idle && control[0] && length > 0) begin
control <= 0;
end
end
end

always @(*) begin
case (reg_addr[7:0])
8'h00: reg_rdata = src_addr;
8'h04: reg_rdata = dst_addr;
8'h08: reg_rdata = length;
8'h0c: reg_rdata = burst_size;
8'h10: reg_rdata = control;
8'h14: reg_rdata = status;
default: reg_rdata = 0;
endcase
end

always @(posedge aclk or negedge aresetn) begin
if (!aresetn) begin
state <= idle;
status <= 0;
current_src <= 0;
current_dst <= 0;
remaining <= 0;
burst_len <= 0;
write_ptr <= 0;
read_ptr <= 0;

m_axi_arid <= 0;
m_axi_araddr <= 0;
m_axi_arlen <= 0;
m_axi_arvalid <= 0;
m_axi_rready <= 0;

m_axi_awid <= 0;
m_axi_awaddr <= 0;
m_axi_awlen <= 0;
m_axi_awvalid <= 0;

m_axi_wdata <= 0;
m_axi_wlast <= 0;
m_axi_wvalid <= 0;
m_axi_bready <= 0;
end
else begin
case (state)

idle: begin
if (control[0] && length > 0) begin
current_src <= src_addr;
current_dst <= dst_addr;
remaining <= length;
status <= 32'h1;
state <= read_addr;
end
end

read_addr: begin
if (!m_axi_arvalid) begin
if (remaining > burst_size) begin
burst_len <= burst_size - 1;
m_axi_arlen <= burst_size - 1;
end
else begin
burst_len <= remaining - 1;
m_axi_arlen <= remaining - 1;
end

m_axi_araddr <= current_src;
m_axi_arid <= 0;
m_axi_arvalid <= 1;
write_ptr <= 0;
end
else if (m_axi_arvalid && m_axi_arready) begin
m_axi_arvalid <= 0;
m_axi_rready <= 1;
state <= read_data;
end
end

read_data: begin
if (m_axi_rvalid && m_axi_rready) begin
buffer[write_ptr] <= m_axi_rdata;

if (m_axi_rlast) begin
m_axi_rready <= 0;
state <= write_addr;
end
else begin
write_ptr <= write_ptr + 1;
end
end
end

write_addr: begin
if (!m_axi_awvalid) begin
m_axi_awaddr <= current_dst;
m_axi_awid <= 0;
m_axi_awlen <= burst_len;
m_axi_awvalid <= 1;
read_ptr <= 0;
end
else if (m_axi_awvalid && m_axi_awready) begin
m_axi_awvalid <= 0;
m_axi_wdata <= buffer[0];
m_axi_wvalid <= 1;

if (burst_len == 0)
m_axi_wlast <= 1;
else
m_axi_wlast <= 0;

state <= write_data;
end
end

write_data: begin
if (m_axi_wvalid && m_axi_wready) begin
if (m_axi_wlast) begin
m_axi_wvalid <= 0;
m_axi_wlast <= 0;
m_axi_bready <= 1;
state <= write_resp;
end
else begin
read_ptr <= read_ptr + 1;
m_axi_wdata <= buffer[read_ptr + 1];

if (read_ptr + 1 == burst_len)
m_axi_wlast <= 1;
end
end
end

write_resp: begin
if (m_axi_bvalid && m_axi_bready) begin
m_axi_bready <= 0;

current_src <= current_src + ((burst_len + 1) * 4);
current_dst <= current_dst + ((burst_len + 1) * 4);
remaining <= remaining - (burst_len + 1);

if (remaining == burst_len + 1)
state <= done;
else
state <= read_addr;
end
end

done: begin
status <= 32'h2;
state <= idle;
end

endcase
end
end

endmodule
