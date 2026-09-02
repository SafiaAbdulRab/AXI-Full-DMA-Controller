module axi_dma_top (
input wire clk,
input wire rst_n,

input wire reg_wr_en,
input wire [31:0] reg_addr,
input wire [31:0] reg_wdata,

output wire [31:0] reg_rdata,
output wire dma_done_irq
);

wire [3:0] arid;
wire [3:0] awid;
wire [3:0] rid;
wire [3:0] bid;

wire [31:0] araddr;
wire [31:0] awaddr;
wire [31:0] wdata;
wire [31:0] rdata;

wire [7:0] arlen;
wire [7:0] awlen;

wire [2:0] arsize;
wire [2:0] awsize;

wire [1:0] arburst;
wire [1:0] awburst;

wire [1:0] rresp;
wire [1:0] bresp;

wire [3:0] wstrb;

wire arvalid;
wire arready;

wire rvalid;
wire rready;
wire rlast;

wire awvalid;
wire awready;

wire wvalid;
wire wready;
wire wlast;

wire bvalid;
wire bready;

dma dma_inst (
.aclk(clk),
.aresetn(rst_n),
.reg_wr_en(reg_wr_en),
.reg_addr(reg_addr),
.reg_wdata(reg_wdata),
.reg_rdata(reg_rdata),
.dma_done_irq(dma_done_irq),

.m_axi_arid(arid),
.m_axi_araddr(araddr),
.m_axi_arlen(arlen),
.m_axi_arsize(arsize),
.m_axi_arburst(arburst),
.m_axi_arvalid(arvalid),
.m_axi_arready(arready),

.m_axi_rid(rid),
.m_axi_rdata(rdata),
.m_axi_rresp(rresp),
.m_axi_rlast(rlast),
.m_axi_rvalid(rvalid),
.m_axi_rready(rready),

.m_axi_awid(awid),
.m_axi_awaddr(awaddr),
.m_axi_awlen(awlen),
.m_axi_awsize(awsize),
.m_axi_awburst(awburst),
.m_axi_awvalid(awvalid),
.m_axi_awready(awready),

.m_axi_wdata(wdata),
.m_axi_wstrb(wstrb),
.m_axi_wlast(wlast),
.m_axi_wvalid(wvalid),
.m_axi_wready(wready),

.m_axi_bid(bid),
.m_axi_bresp(bresp),
.m_axi_bvalid(bvalid),
.m_axi_bready(bready)
);

axi mem_slave (
.aclk(clk),
.aresetn(rst_n),

.awid(awid),
.awaddr(awaddr),
.awlen(awlen),
.awsize(awsize),
.awburst(awburst),
.awvalid(awvalid),
.awready(awready),

.wdata(wdata),
.wstrb(wstrb),
.wlast(wlast),
.wvalid(wvalid),
.wready(wready),

.bid(bid),
.bresp(bresp),
.bvalid(bvalid),
.bready(bready),

.arid(arid),
.araddr(araddr),
.arlen(arlen),
.arsize(arsize),
.arburst(arburst),
.arvalid(arvalid),
.arready(arready),

.rid(rid),
.rdata(rdata),
.rresp(rresp),
.rlast(rlast),
.rvalid(rvalid),
.rready(rready)
);

endmodule
