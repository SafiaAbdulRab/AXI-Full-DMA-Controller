`timescale 1ns/1ps

module tb_axi_dma;

reg clk;
reg rst_n;

reg reg_wr_en;
reg [31:0] reg_addr;
reg [31:0] reg_wdata;

wire [31:0] reg_rdata;
wire dma_done_irq;

axi_dma_top dut (
.clk(clk),
.rst_n(rst_n),
.reg_wr_en(reg_wr_en),
.reg_addr(reg_addr),
.reg_wdata(reg_wdata),
.reg_rdata(reg_rdata),
.dma_done_irq(dma_done_irq)
);

initial begin
clk = 0;
end

always #5 clk = ~clk;

task write_reg;
input [31:0] addr;
input [31:0] data;
begin
@(negedge clk);
reg_addr = addr;
reg_wdata = data;
reg_wr_en = 1;

@(negedge clk);
reg_wr_en = 0;
end
endtask

initial begin

rst_n = 0;
reg_wr_en = 0;
reg_addr = 0;
reg_wdata = 0;

#20;

rst_n = 1;

#20;

dut.mem_slave.mem[0] = 32'hA0000000;
dut.mem_slave.mem[1] = 32'hA0000001;
dut.mem_slave.mem[2] = 32'hA0000002;
dut.mem_slave.mem[3] = 32'hA0000003;
dut.mem_slave.mem[4] = 32'hA0000004;
dut.mem_slave.mem[5] = 32'hA0000005;
dut.mem_slave.mem[6] = 32'hA0000006;
dut.mem_slave.mem[7] = 32'hA0000007;

$display("DMA transfer started");

write_reg(32'h00, 32'h00000000);
write_reg(32'h04, 32'h00000040);
write_reg(32'h08, 32'd8);
write_reg(32'h0c, 32'd4);
write_reg(32'h10, 32'h00000001);

wait(dma_done_irq == 1);

@(posedge clk);

$display("Checking destination memory");

if (dut.mem_slave.mem[16] == 32'hA0000000)
$display("PASS: mem[16] = %h", dut.mem_slave.mem[16]);
else
$display("FAIL: mem[16] = %h", dut.mem_slave.mem[16]);

if (dut.mem_slave.mem[17] == 32'hA0000001)
$display("PASS: mem[17] = %h", dut.mem_slave.mem[17]);
else
$display("FAIL: mem[17] = %h", dut.mem_slave.mem[17]);

if (dut.mem_slave.mem[18] == 32'hA0000002)
$display("PASS: mem[18] = %h", dut.mem_slave.mem[18]);
else
$display("FAIL: mem[18] = %h", dut.mem_slave.mem[18]);

if (dut.mem_slave.mem[19] == 32'hA0000003)
$display("PASS: mem[19] = %h", dut.mem_slave.mem[19]);
else
$display("FAIL: mem[19] = %h", dut.mem_slave.mem[19]);

if (dut.mem_slave.mem[20] == 32'hA0000004)
$display("PASS: mem[20] = %h", dut.mem_slave.mem[20]);
else
$display("FAIL: mem[20] = %h", dut.mem_slave.mem[20]);

if (dut.mem_slave.mem[21] == 32'hA0000005)
$display("PASS: mem[21] = %h", dut.mem_slave.mem[21]);
else
$display("FAIL: mem[21] = %h", dut.mem_slave.mem[21]);

if (dut.mem_slave.mem[22] == 32'hA0000006)
$display("PASS: mem[22] = %h", dut.mem_slave.mem[22]);
else
$display("FAIL: mem[22] = %h", dut.mem_slave.mem[22]);

if (dut.mem_slave.mem[23] == 32'hA0000007)
$display("PASS: mem[23] = %h", dut.mem_slave.mem[23]);
else
$display("FAIL: mem[23] = %h", dut.mem_slave.mem[23]);

$display("DMA transfer completed");

#20;

$finish;

end

endmodule
