/*
    Copyright Nam_exx00 All Rights Reserved

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.
*/

module NT12193_CU#(
    parameter init = 0,
    parameter vendor = 0; // (0 = NULL)
    parameter model = 0; // (0 = NULL)
    parameter std = 0 // (0 = NULL)
)(
    // System
    input clock, reset,

    // I/O
    output reg req,
    input ack,
    output reg mode, // (0 = Read; 1 = Write)
    output reg dob, // (0 = False; 1 = True)
    output reg [15:0] addr,
    input [15:0] rd,
    output reg [15:0] wd
);
    reg [15:0] val;
    reg [15:0] prm;
    reg [15:0] p;
    reg x;
    reg [15:0] tmp [8];

    reg ready;
    reg [7:0] inst;

    always @(posedge clock or negedge reset)
        if (reset) begin
            case (ready)
                0: if (req && ack) begin
                    inst <= rd;
                    p <= p + 1;
                    req <= 0;
                    ready <= 1;
                end else begin
                    // Information
                    mode <= 0; // Read
                    dob <= 0; 
                    addr <= p;
                    req <= 1;
                end
                1: case (inst[1:0])
                    2'b00: begin // SET
                        val <= inst[7:2];
                        ready <= 0;
                    end
                    2'b01: begin // WTH
                        val <= val + inst[7:2];
                        ready <= 0;
                    end
                    2'b10: begin // LRG
                        val <= val << inst[7:2];
                        ready <= 0;
                    end
                    2'b11: case (inst[7:2])
                        8'h00: begin // PRM
                            prm <= val;
                            ready <= 0; 
                        end
                        8'h01: begin // ADD
                            val <= val + prm;
                            ready <= 0; 
                        end
                        8'h02: begin // SUB
                            val <= val - prm;
                            ready <= 0; 
                        end
                        8'h03: begin // AND
                            val <= val & prm;
                            ready <= 0; 
                        end
                        8'h04: begin // OR
                            val <= val | prm;
                            ready <= 0; 
                        end
                        8'h05: begin // XOR
                            val <= val ^ prm;
                            ready <= 0; 
                        end
                        8'h06: begin // LS
                            val <= val << prm;
                            ready <= 0; 
                        end
                        8'h07: begin // RS
                            val <= val >> prm;
                            ready <= 0; 
                        end
                        8'h08: begin // ARS
                            val <= $signed(val) >> $signed(prm);
                            ready <= 0; 
                        end
                        8'h09: begin // NEQ
                            val <= (val != prm) ? 1 : 0;
                            ready <= 0; 
                        end
                        8'h0A: begin // LT
                            val <= (val < prm) ? 1 : 0;
                            ready <= 0; 
                        end
                        8'h0B: begin // ILT
                            val <= ($signed(val) < $signed(prm)) ? 1 : 0;
                            ready <= 0; 
                        end
                        8'h0C: begin // RED
                            val <= p;
                            ready <= 0; 
                        end
                        8'h0D: begin // WRT
                            p <= val;
                            ready <= 0; 
                        end
                        8'h0E: begin // TMP
                            tmp[prm] <= val;
                            ready <= 0; 
                        end
                        8'h0F: begin // GET
                            val <= tmp[prm];
                            ready <= 0; 
                        end
                        8'h10: begin // LD
                            if (req && ack) begin
                                val <= rd;
                                req <= 0;
                                ready <= 0; 
                            end else begin
                                // Information
                                mode <= 0; // Read
                                dob <= 0; 
                                addr <= val;
                                req <= 1;
                            end
                        end
                        8'h11: begin // STR
                            if (req && ack) begin
                                req <= 0;
                                ready <= 0; 
                            end else begin
                                // Information
                                mode <= 1; // Write
                                dob <= 0; 
                                addr <= val;
                                wd <= prm;
                                req <= 1;
                            end
                        end
                        8'h12: begin // LDS
                            if (req && ack) begin
                                val <= rd;
                                req <= 0;
                                ready <= 0; 
                            end else begin
                                // Information
                                mode <= 0; // Read
                                dob <= 1; 
                                addr <= val;
                                req <= 1;
                            end
                        end
                        8'h13: begin // STRS
                            if (req && ack) begin
                                req <= 0;
                                ready <= 0; 
                            end else begin
                                // Information
                                mode <= 1; // Write
                                dob <= 1; 
                                addr <= val;
                                wd <= prm;
                                req <= 1;
                            end
                        end
                        8'h14: begin
                            case (val) // INF
                                16'h0000: val <= vendor; // VDR
                                16'h0001: val <= model; // MDL
                                16'h0002: val <= std; // STD
                                16'h0003: val <= 1; // FMT (0 = NULL; 1 = NT12193_CU)
                                16'h0001: val <= 8; // CNT (0 = NULL)
                                default: val <= 0; // UNK
                            endcase
                            ready <= 0;
                        end
                        8'h15: begin // WIT
                            if ((req && ack) && (rd == val)) begin
                                req <= 0;
                                ready <= 0; 
                            end else begin
                                // Information
                                mode <= 0; // Read
                                dob <= 0; 
                                addr <= prm;
                                req <= 1;
                            end
                        end
                        8'h16: begin // WITS
                            if ((req && ack) && (rd == val)) begin
                                req <= 0;
                                ready <= 0; 
                            end else begin
                                // Information
                                mode <= 0; // Read
                                dob <= 1; 
                                addr <= prm;
                                req <= 1;
                            end
                        end
                        default: ready <= 0;
                    endcase
                endcase
            endcase
        end else begin
            p <= init;
            req <= 0;
            ready <= 0; 
            x <= 0;
        end
endmodule