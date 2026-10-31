# NTUST Computer Organization 2025 Fall

這個 repository 收錄臺科大 114-1 計算機組織（阮聖彰老師）課程的講義與兩個實驗：以 RISC-V 為基礎，
從單週期 CPU 做到五階段管線化 CPU。

## 專案結構

```text
.
├── README.md
├── L0 ... L5 *.pdf       # 課程講義
├── RISCV_CARD.pdf        # RISC-V 指令表
├── Lab1/                 # 單週期 CPU 與組合語言
└── Lab2/                 # 五階段管線化 CPU 與自訂指令 SWAI
```

## 開發環境

- ISA：RISC-V（RV32I 子集）
- HDL：Verilog
- 模擬與除錯：Synopsys VCS、Verdi
- 合成：Synopsys Design Compiler
- 軟體驗證：Spike

## Lab 1：單週期 CPU 與組合語言

題目說明：[`Lab1/1141_LAB_1.docx`](Lab1/1141_LAB_1.docx)、[`Lab1/1141_LAB1.pptx`](Lab1/1141_LAB1.pptx)  
報告：[`Lab1/NTU-r13945041_LAB1/Report.pdf`](Lab1/NTU-r13945041_LAB1/Report.pdf)

- 用 RISC-V 組合語言寫 Fibonacci 的迴圈版與遞迴版（`Asmcode/`）。迴圈版因為硬體不支援 `blt`，改用 `slt` 搭配 `beq`；
  遞迴版處理 `sp` 與 `ra` 的保存與恢復。
- 用 Verilog 實作單週期 CPU（`Verilog/`），以 VCS 通過 testbench，並把迴圈版 Fibonacci 轉成機器碼放到 CPU 上執行。
- 用 Design Compiler 合成，critical path 滿足時序（slack > 0）。

組合語言的編譯與 Spike 模擬指令在 [`Lab1/LAB1_command.txt`](Lab1/LAB1_command.txt)。

## Lab 2：五階段管線化 CPU

題目說明：[`Lab2/1141_LAB_2.docx`](Lab2/1141_LAB_2.docx)、[`Lab2/1141_LAB2.pptx`](Lab2/1141_LAB2.pptx)  
報告：[`Lab2/NTU-r13945041_LAB2/Report.pdf`](Lab2/NTU-r13945041_LAB2/Report.pdf)

- 把 CPU 分成 IF、ID、EX、MEM、WB 五個階段（`Pipelined_CPU.v`、`Pipe_Reg.v`）。
- 處理 hazards：指令與資料記憶體分開（structure hazard）、forwarding 與 load-use stall（data hazard）、branch（control hazard）。
- 新增自訂指令 SWAI（Store Word + Add Immediate），把 store word 與 add immediate 合成一個指令，減少陣列走訪時的指令數。
- 合成結果：加入 SWAI 後，面積由約 184.6k 增加到 194.0k（約 5%）；clock 週期 10 ns 時 slack 為 0，滿足時序。
