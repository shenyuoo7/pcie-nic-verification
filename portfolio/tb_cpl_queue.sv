`timescale 1ns / 1ps
module tb_cpl_queue;
    bit clk = 0;
    always #5 clk = ~clk;
    logic rst = 1, enable = 0;
    logic [1:0] s_axis_enqueue_req_queue;
    logic [7:0] s_axis_enqueue_req_tag, s_axis_enqueue_commit_op_tag;
    logic s_axis_enqueue_req_valid = 0, s_axis_enqueue_commit_valid = 0;
    wire s_axis_enqueue_req_ready, s_axis_enqueue_commit_ready;
    wire m_axis_enqueue_resp_valid;
    logic m_axis_enqueue_resp_ready = 0;
    wire [1:0] m_axis_enqueue_resp_queue;
    wire [15:0] m_axis_enqueue_resp_ptr;
    wire m_axis_enqueue_resp_phase, m_axis_enqueue_resp_full, m_axis_enqueue_resp_error;
    wire [63:0] m_axis_enqueue_resp_addr;
    wire [7:0] m_axis_enqueue_resp_tag, m_axis_enqueue_resp_op_tag, m_axis_enqueue_resp_event;
    logic [5:0] s_axil_awaddr;
    logic [31:0] s_axil_wdata;
    logic s_axil_awvalid = 0, s_axil_wvalid = 0;
    wire s_axil_awready, s_axil_wready, s_axil_bvalid;
    wire [1:0] s_axil_bresp;
    int successful = 0, rejected = 0, held = 0;
    int unsigned prod[2], cons[2];
    logic [63:0] bases[2];

    typedef struct packed {
        logic [1:0] queue_id;
        logic [15:0] pointer;
        logic phase;
        logic [63:0] address;
        logic [7:0] tag, op_tag, event_id;
        logic full, error;
    } response_t;
    response_t response;
    assign response = {m_axis_enqueue_resp_queue, m_axis_enqueue_resp_ptr,
                       m_axis_enqueue_resp_phase, m_axis_enqueue_resp_addr,
                       m_axis_enqueue_resp_tag, m_axis_enqueue_resp_op_tag,
                       m_axis_enqueue_resp_event, m_axis_enqueue_resp_full,
                       m_axis_enqueue_resp_error};

    cpl_queue_manager #(.QUEUE_INDEX_WIDTH(2), .PIPELINE(2)) dut (
        .clk, .rst, .enable,
        .s_axis_enqueue_req_queue, .s_axis_enqueue_req_tag,
        .s_axis_enqueue_req_valid, .s_axis_enqueue_req_ready,
        .m_axis_enqueue_resp_queue, .m_axis_enqueue_resp_ptr, .m_axis_enqueue_resp_phase,
        .m_axis_enqueue_resp_addr, .m_axis_enqueue_resp_event, .m_axis_enqueue_resp_tag,
        .m_axis_enqueue_resp_op_tag, .m_axis_enqueue_resp_full, .m_axis_enqueue_resp_error,
        .m_axis_enqueue_resp_valid, .m_axis_enqueue_resp_ready,
        .s_axis_enqueue_commit_op_tag, .s_axis_enqueue_commit_valid, .s_axis_enqueue_commit_ready,
        .m_axis_event(), .m_axis_event_source(), .m_axis_event_valid(), .m_axis_event_ready(1'b1),
        .s_axil_awaddr, .s_axil_awprot(3'b000), .s_axil_awvalid, .s_axil_awready,
        .s_axil_wdata, .s_axil_wstrb(4'b1111), .s_axil_wvalid, .s_axil_wready,
        .s_axil_bresp, .s_axil_bvalid, .s_axil_bready(1'b1),
        .s_axil_araddr(6'b000000), .s_axil_arprot(3'b000), .s_axil_arvalid(1'b0),
        .s_axil_arready(), .s_axil_rdata(), .s_axil_rresp(),
        .s_axil_rvalid(), .s_axil_rready(1'b1)
    );

    task write_reg(input int q, input int offset, input logic [31:0] value);
        @(negedge clk);
        s_axil_awaddr = 6'(q*16 + offset);
        s_axil_wdata = value;
        s_axil_awvalid = 1;
        s_axil_wvalid = 1;
        while (s_axil_awvalid || s_axil_wvalid) begin
            bit aw_done, w_done;
            @(posedge clk);
            aw_done = s_axil_awready;
            w_done = s_axil_wready;
            @(negedge clk);
            if (aw_done) s_axil_awvalid = 0;
            if (w_done) s_axil_wvalid = 0;
        end
        do @(posedge clk); while (!s_axil_bvalid);
        if (s_axil_bresp !== 2'b00) $fatal(1, "AXI-Lite error %b", s_axil_bresp);
    endtask

    task set_cons(input int q, input int unsigned ptr);
        cons[q] = ptr & 16'hffff;
        write_reg(q, 8, 32'h8090_0000 | cons[q]);
    endtask

    task init_queue(input int q, input int unsigned initial_ptr);
        prod[q] = initial_ptr;
        bases[q] = (q + 1) * 64'h10000;
        write_reg(q, 0, bases[q][31:0]);
        write_reg(q, 4, bases[q][63:32]);
        write_reg(q, 8, 32'h8002_0002); // Four slots.
        write_reg(q, 8, 32'hc000_0000 | (q + 4));
        write_reg(q, 8, 32'h8080_0000 | prod[q]);
        set_cons(q, prod[q]);
        write_reg(q, 8, 32'h4000_0101);
    endtask

    task enqueue(input int q, input logic [7:0] tag, input int pause_cycles);
        response_t saved;
        bit full;
        logic [15:0] ptr;
        @(negedge clk);
        s_axis_enqueue_req_valid = 1;
        s_axis_enqueue_req_queue = 2'(q);
        s_axis_enqueue_req_tag = tag;
        do @(posedge clk); while (!s_axis_enqueue_req_ready);
        @(negedge clk);
        s_axis_enqueue_req_valid = 0;
        do @(negedge clk); while (!m_axis_enqueue_resp_valid);
        saved = response;
        ptr = 16'(prod[q]);
        full = ((prod[q] - cons[q]) & 16'hffff) == 4;
        if (saved.queue_id !== 2'(q) || saved.tag !== tag || saved.error !== 0 ||
            saved.full !== full)
            $fatal(1, "wrong routing/full for q=%0d tag=%0d response=%h", q, tag, saved);
        if (!full && (saved.pointer !== ptr || saved.phase !== !ptr[2] ||
                      saved.address !== bases[q] + (ptr & 16'h0003)*16 ||
                      saved.event_id !== 8'(q + 4)))
            $fatal(1, "wrong pointer/phase/address/EQ for q=%0d ptr=%h resp=%h", q, ptr, saved);
        repeat (pause_cycles) begin
            @(negedge clk);
            if (!m_axis_enqueue_resp_valid || response !== saved)
                $fatal(1, "completion response changed under backpressure");
            held++;
        end
        m_axis_enqueue_resp_ready = 1;
        @(posedge clk);
        @(negedge clk);
        m_axis_enqueue_resp_ready = 0;
        if (full) begin
            rejected++;
        end else begin
            s_axis_enqueue_commit_valid = 1;
            s_axis_enqueue_commit_op_tag = saved.op_tag;
            do @(posedge clk); while (!s_axis_enqueue_commit_ready);
            @(negedge clk);
            s_axis_enqueue_commit_valid = 0;
            prod[q] = (prod[q] + 1) & 16'hffff;
            successful++;
        end
    endtask

    initial begin
        #50000;
        $fatal(1, "completion queue test timed out");
    end
    initial begin
        repeat (4) @(negedge clk);
        rst = 0;
        enable = 1;
        init_queue(0, 16'hfffe);
        init_queue(1, 16'hfffc);
        for (int i = 0; i < 4; i++) begin
            enqueue(0, 8'(i+1), i+1);
            enqueue(1, 8'(i+33), 4-i);
        end
        enqueue(0, 8'h81, 5);
        enqueue(1, 8'h82, 7);
        for (int i = 0; i < 12; i++) begin
            set_cons(1, cons[1] + 1);
            enqueue(1, 8'(i+42), i % 3);
            set_cons(0, cons[0] + 1);
            enqueue(0, 8'(i+10), i % 4);
        end
        if (successful != 32 || rejected != 2 || held != 62)
            $fatal(1, "unexpected totals %0d/%0d/%0d", successful, rejected, held);
        $display("PASS: %0d accepted, %0d full rejections, %0d stalled cycles",
                 successful, rejected, held);
        $finish;
    end
endmodule
