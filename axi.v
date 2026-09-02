module axi #(
parameter address_width = 32,
parameter data_width = 32,
parameter id_width = 4
)(
input wire aclk,
input wire aresetn,

input wire [id_width-1:0] awid,
input wire [address_width-1:0] awaddr,
input wire [7:0] awlen,
input wire [2:0] awsize,
input wire [1:0] awburst,
input wire awvalid,
output wire awready,

input wire [data_width-1:0] wdata,
input wire [(data_width/8)-1:0] wstrb,
input wire wlast,
input wire wvalid,
output wire wready,

output reg [id_width-1:0] bid,
output reg [1:0] bresp,
output reg bvalid,
input wire bready,

input wire [id_width-1:0] arid,
input wire [address_width-1:0] araddr,
input wire [7:0] arlen,
input wire [2:0] arsize,
input wire [1:0] arburst,
input wire arvalid,
output wire arready,

output reg [id_width-1:0] rid,
output reg [data_width-1:0] rdata,
output reg [1:0] rresp,
output reg rlast,
output reg rvalid,
input wire rready
);

reg [data_width-1:0] mem [0:255];

reg [1:0] write_state;
reg [address_width-1:0] write_addr;
reg [7:0] write_count;
reg [id_width-1:0] write_id;

reg [1:0] read_state;
reg [address_width-1:0] read_addr;
reg [7:0] read_count;
reg [7:0] read_len;
reg [id_width-1:0] read_id;

localparam write_idle = 2'd0;
localparam write_data = 2'd1;
localparam write_resp = 2'd2;

localparam read_idle = 2'd0;
localparam read_data = 2'd1;

integer i;

assign awready = (write_state == write_idle) && !bvalid;
assign wready = (write_state == write_data);
assign arready = (read_state == read_idle) && !rvalid;

always @(posedge aclk or negedge aresetn) begin
if (!aresetn) begin
write_state <= write_idle;
bvalid <= 0;
bid <= 0;
bresp <= 0;
write_addr <= 0;
write_count <= 0;
write_id <= 0;

for (i = 0; i < 256; i = i + 1)
mem[i] <= 0;
end
else begin
case (write_state)

write_idle: begin
if (awvalid && awready) begin
write_addr <= awaddr;
write_count <= awlen;
write_id <= awid;
write_state <= write_data;
end
end

write_data: begin
if (wvalid && wready) begin

if (wstrb[0])
mem[write_addr[9:2]][7:0] <= wdata[7:0];

if (wstrb[1])
mem[write_addr[9:2]][15:8] <= wdata[15:8];

if (wstrb[2])
mem[write_addr[9:2]][23:16] <= wdata[23:16];

if (wstrb[3])
mem[write_addr[9:2]][31:24] <= wdata[31:24];

write_addr <= write_addr + 4;

if (wlast || write_count == 0) begin
bvalid <= 1;
bid <= write_id;
bresp <= 2'b00;
write_state <= write_resp;
end
else begin
write_count <= write_count - 1;
end
end
end

write_resp: begin
if (bvalid && bready) begin
bvalid <= 0;
write_state <= write_idle;
end
end

endcase
end
end

always @(posedge aclk or negedge aresetn) begin
if (!aresetn) begin
read_state <= read_idle;
rvalid <= 0;
rlast <= 0;
rid <= 0;
rdata <= 0;
rresp <= 0;
read_addr <= 0;
read_count <= 0;
read_len <= 0;
read_id <= 0;
end
else begin
case (read_state)

read_idle: begin
if (arvalid && arready) begin
read_addr <= araddr;
read_count <= 0;
read_len <= arlen;
read_id <= arid;
rid <= arid;
rdata <= mem[araddr[9:2]];
rresp <= 2'b00;
rvalid <= 1;

if (arlen == 0)
rlast <= 1;
else
rlast <= 0;

read_state <= read_data;
end
end

read_data: begin
if (rvalid && rready) begin

if (read_count == read_len) begin
rvalid <= 0;
rlast <= 0;
read_state <= read_idle;
end
else begin
read_count <= read_count + 1;
read_addr <= read_addr + 4;
rdata <= mem[(read_addr + 4) >> 2];

if (read_count + 1 == read_len)
rlast <= 1;
else
rlast <= 0;
end
end
end

endcase
end
end

endmodule
