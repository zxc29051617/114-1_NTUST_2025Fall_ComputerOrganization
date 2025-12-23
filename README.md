# 114-1_NTUST_2025Fall_ComputerOrganization
RISC-V CPU Design and Verification: From Single-Cycle to Pipelined
這份專案是 國立臺灣科技大學 計算機組織 (Computer Organization) 課程的實作成果。
專案內容包含基於 RISC-V 指令集架構 (ISA) 的處理器設計、驗證與合成。

專案分為兩個主要部分：

Lab 1: 實作單週期 (Single-Cycle) CPU 並完成組合語言程式的軟硬體整合測試。

Lab 2: 將架構升級為五階段管線化 (5-Stage Pipelined) CPU，處理各類 Hazards，並擴充客製化指令 SWAI。

Development Environment
ISA: RISC-V (RV32I Subset)

HDL: Verilog

Simulation: Synopsys VCS

Waveform Debug: Verdi

Synthesis: Synopsys Design Compiler

Software Verification: Spike Simulator

Lab 1: Single-Cycle CPU & Assembly Programming
本階段目標為建立對 RISC-V 架構的基礎認識，並完成從「軟體演算法」到「硬體電路執行」的完整驗證流程。

1. RISC-V Assembly Implementation
實作了兩種版本的Fibonacci Sequence計算程式：

Iterative Approach: 針對未支援 blt 的硬體限制，改用 slt 搭配 beq 實現迴圈控制。

Recursive Approach: 實作遞迴邏輯，正確處理 Stack Pointer (sp) 與 Return Address (ra) 的保存與恢復，驗證 Function Call Convention。

2. RTL Verification & Synthesis
RTL Simulation: 使用 VCS 驗證 Single-Cycle CPU 行為，通過 TestBench (TB1) 所有測資。

Hardware Integration: 將自行撰寫的 Iterative Fibonacci 組合語言轉為機器碼，作為 TestBench (TB2) 輸入，成功在硬體上執行並算出正確結果。

Logic Synthesis: 使用 Design Compiler 進行合成，確認 Critical Path 滿足時序要求 (Slack > 0)。

Lab 2: Pipelined CPU & Instruction Extension
本階段將 CPU 架構升級為 Pipelined 版本，以提升指令吞吐量 (Throughput)，並分析新增指令對 Area 與 Timing 的影響。

1. 5-Stage Pipelined Architecture
將執行流程切割為 IF, ID, EX, MEM, WB 五個階段，並解決了 Pipeline 帶來的 Hazards：

Structure Hazard: 分離指令記憶體 (IM) 與資料記憶體 (DM)。

Data Hazard: 實作 Forwarding Unit 解決 RAW 相依性；針對 Load-Use case 實作 Stalling 機制。


Control Hazard: 處理 Branch 指令帶來的控制流問題 。
+1

2. Custom Instruction: SWAI
為了優化特定的記憶體存取模式（如陣列遍歷），擴充了指令集，新增 SWAI (Store Word + Add Immediate) 指令。

功能: 將 Store Word 與 Add Immediate 合併為單一指令。


優點: 減少指令總數 (Instruction Count, IC)，提升程式碼密度與執行效能 。

代價: 增加硬體解碼與 ALU 複雜度。

3. Synthesis & Performance Analysis
根據 Design Compiler 的報告分析 ：
+2

Area Trade-off: 導入 SWAI 後，Total Cell Area 由約 184.6k 增加至 194.0k，面積增加約 5%。

Timing: 在 Clock Cycle Time = 10.0ns 的條件下，Slack 為 0.00ns (MET)，確認設計滿足時序收斂。
