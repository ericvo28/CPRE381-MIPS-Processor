-------------------------------------------------------------------------
-- Henry Duwe
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- MIPS_Processor.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a skeleton of a MIPS_Processor  
-- implementation.

-- 01/29/2019 by H3::Design created.
-------------------------------------------------------------------------


-- LIBRARY DECLARATIONS
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;  -- Added for arithmetic operations

library work;
use work.MIPS_types.all;

-- ENTITY DECLARATION OF MIPS_PROCESSOR
entity MIPS_Processor is
  generic(N : integer := DATA_WIDTH);
  port(iCLK            : in std_logic;
       iRST            : in std_logic;
       iInstLd         : in std_logic;
       iInstAddr       : in std_logic_vector(N-1 downto 0);
       iInstExt        : in std_logic_vector(N-1 downto 0);
       oALUOut         : out std_logic_vector(N-1 downto 0)); -- TODO: Hook this up to the output of the ALU. It is important for synthesis that you have this output that can effectively be impacted by all other components so they are not optimized away.

end  MIPS_Processor;


-- ARCHITECTURE DEFINITION STARTS HERE
architecture structure of MIPS_Processor is

  -- REQUIRED SIGNAL DECLARATIONS FOR DATA MEMORY
  signal s_DMemWr       : std_logic; -- TODO: use this signal as the final active high data memory write enable signal
  signal s_DMemAddr     : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory address input
  signal s_DMemData     : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory data input
  signal s_DMemOut      : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the data memory output
 
  -- REQUIRED SIGNAL DECLARATIONS FOR REGISTER FILE
  signal s_RegWr        : std_logic; -- TODO: use this signal as the final active high write enable input to the register file
  signal s_RegWrAddr    : std_logic_vector(4 downto 0); -- TODO: use this signal as the final destination register address input
  signal s_RegWrData    : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory data input

  -- REQUIRED SIGNAL DECLARATIONS FOR INSTRUCTION MEMORY
  signal s_IMemAddr     : std_logic_vector(N-1 downto 0); -- DO NOT ASSIGN THIS SIGNAL, ASSIGN TO s_NextInstAddr INSTEAD
  signal s_NextInstAddr : std_logic_vector(N-1 downto 0); -- TODO: use this signal as your intended final instruction memory address input.
  signal s_Inst         : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the instruction signal 

  -- REQUIRED HALT SIGNAL FOR SIMULATION
  signal s_Halt         : std_logic;  -- TODO: this signal indicates to the simulation that intended program execution has completed. (Opcode: 01 0100)

  -- REQUIRED OVERFLOW SIGNAL FOR EXCEPTION DETECTION
  signal s_Ovfl         : std_logic;  -- TODO: this signal indicates an overflow exception would have been initiated

  -- MEMORY COMPONENT DECLARATION
  component mem is
    generic(ADDR_WIDTH : integer;
            DATA_WIDTH : integer);
    port(
          clk          : in std_logic;
          addr         : in std_logic_vector((ADDR_WIDTH-1) downto 0);
          data         : in std_logic_vector((DATA_WIDTH-1) downto 0);
          we           : in std_logic := '1';
          q            : out std_logic_vector((DATA_WIDTH -1) downto 0));
    end component;

  -- PLACE TO ADD YOUR OWN SIGNALS AND COMPONENTS
  -- TODO: You may add any additional signals or components your implementation 
  --       requires below this comment

  -- ALU COMPONENT DECLARATION
  component ALU is
    generic(N: integer := 32);

    port(
      i_Clk   :   in std_logic;
      i_A     :   in std_logic_vector(N-1 downto 0);  -- Operand A input.
      i_B     :   in std_logic_vector(N-1 downto 0);  -- Operand B input.
      instr   :   in std_logic_vector(N-1 downto 0);
      ALUOp   :   in std_logic_vector(3 downto 0);    -- Select operation
      o_Sum   :   out std_logic_vector(N-1 downto 0); -- Output 
      o_zero  :   out std_logic;                      -- Zero flag
      o_Ovr   :   out std_logic
    );
  end component;

  -- CONTROL COMPONENT DECLARATION
  component controlunit is
    port(
      opcode      : in std_logic_vector(5 downto 0);
      func        : in std_logic_vector(5 downto 0);
      regDst      : out std_logic;
      jump        : out std_logic;
      jal         : out std_logic;
      jr          : out std_logic;
      branch      : out std_logic;
      branchnot	  : out std_logic;
      memRead     : out std_logic;
      memToReg    : out std_logic;
      ALUOp       : out std_logic_vector(3 downto 0);
      memWrite    : out std_logic;
      regWrite    : out std_logic;
      ALUSrc      : out std_logic;
      signExt     : out std_logic -- 0 if zeroextend 1 if signextend
    );
  end component;

  -- ADDITIONAL COMPONENT DECLARATIONS
  -- REGISTER FILE COMPONENT DECLARATION
  component RegisterFile is
    Port (
      i_Clk       : in  std_logic;
      i_Rst       : in  std_logic;
      i_ReadReg1  : in  std_logic_vector(4 downto 0);
      i_ReadReg2  : in  std_logic_vector(4 downto 0);
      i_WriteReg  : in  std_logic_vector(4 downto 0);
      i_WriteData : in  std_logic_vector(31 downto 0);
      i_RegWrite  : in  std_logic;
      o_ReadData1 : out std_logic_vector(31 downto 0);
      o_ReadData2 : out std_logic_vector(31 downto 0)
    );
  end component;

  -- PROGRAM COUNTER COMPONENT DECLARATION
  component ProgramCounter is
    port(
      i_CLK   : in std_logic;     -- Clock input
      i_RST   : in std_logic;
      PCin    : in std_logic_vector(31 downto 0); -- Updated value coming in
      PCout   : out std_logic_vector(31 downto 0)  -- Currently stored value
    );
  end component;

  -- EXTENDER COMPONENT DECLARATION
  component Extender is
    port(
      signExt : in std_logic;
      i_S : in std_logic_vector(15 downto 0);
      o_S : out std_logic_vector(31 downto 0)
    );
  end component;

  -- N-BIT 2-TO-1 MULTIPLEXER COMPONENT DECLARATION
  component mux2t1_N is
    generic(N : integer := 32);
    port(
      i_S   : in std_logic;                -- Select bit
      i_D0  : in std_logic_vector(N-1 downto 0);  -- Input 0
      i_D1  : in std_logic_vector(N-1 downto 0);  -- Input 1
      o_O   : out std_logic_vector(N-1 downto 0)  -- Output
    );
  end component;

  component barrel_shifter is 
    port(i_clk  : in std_logic; -- Clock input
        i_I     : in std_logic_vector(31 downto 0); -- 32 bit input value
        i_S     : in std_logic_vector(4 downto 0); -- bit shift amount
        i_A     : in std_logic; -- 0 is logic, 1 is arithmetic
        i_D     : in std_logic; -- controls direction 0 is left, 1 is right
        o_O     : out std_logic_vector(31 downto 0)); -- 32 bit output
  end component;

  -- ADDITIONAL SIGNAL DECLARATIONS
  signal s_RegDst     : std_logic;
  signal s_Jump       : std_logic;
  signal s_Jal        : std_logic;
  signal s_Jr         : std_logic;
  signal s_Branch     : std_logic;
  signal s_BranchNot  : std_logic;
  signal s_MemRead    : std_logic;
  signal s_MemToReg   : std_logic;
  signal s_ALUOp      : std_logic_vector(3 downto 0);
  signal s_MemWrite   : std_logic;
  signal s_RegWrite   : std_logic;
  signal s_ALUSrc     : std_logic;

  signal s_ReadData1  : std_logic_vector(31 downto 0);
  signal s_ReadData2  : std_logic_vector(31 downto 0);

  signal s_ALUInputB  : std_logic_vector(31 downto 0);
  signal s_ALUResult  : std_logic_vector(31 downto 0);
  signal s_Zero       : std_logic;

  signal s_SignExtImm : std_logic_vector(31 downto 0);

  signal s_PCPlus4    : std_logic_vector(31 downto 0);
  signal s_BranchTarget : std_logic_vector(31 downto 0);
  signal s_BranchTaken  : std_logic;
  signal s_BranchTakenNot  : std_logic;
  signal s_SignExtImmShifted : std_logic_vector(31 downto 0);
  signal s_PCBranchMux : std_logic_vector(31 downto 0);
  signal s_JumpAddr    : std_logic_vector(31 downto 0);
  signal s_NextPC      : std_logic_vector(31 downto 0);
  signal s_signExt     : std_logic;
  signal s_jrAddr      : std_logic_vector(31 downto 0);
  -- For shift left 2
  signal s_InstructionShifted : std_logic_vector(31 downto 0);

begin

  -- INSTRUCTION MEMORY ADDRESS SELECTION LOGIC
  -- TODO: This is required to be your final input to your instruction memory. This provides a feasible method to externally load the memory module which means that the synthesis tool must assume it knows nothing about the values stored in the instruction memory. If this is not included, much, if not all of the design is optimized out because the synthesis tool will believe the memory to be all zeros.
  with iInstLd select
    s_IMemAddr <= s_NextInstAddr when '0',
      iInstAddr when others;

  -- INSTRUCTION MEMORY INSTANTIATION
  IMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_IMemAddr(11 downto 2),
             data => iInstExt,
             we   => iInstLd,
             q    => s_Inst);
  
  -- DATA MEMORY INSTANTIATION
  DMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_DMemAddr(11 downto 2),
             data => s_DMemData,
             we   => s_DMemWr,
             q    => s_DMemOut);

  -- CONNECT HALT AND OVERFLOW SIGNALS
  -- TODO: Ensure that s_Halt is connected to an output control signal produced from decoding the Halt instruction (Opcode: 01 0100)
  -- TODO: Ensure that s_Ovfl is connected to the overflow output of your ALU
  s_Halt <= '1' when s_Inst(31 downto 26) = "010100" else '0';

  -- BEGIN IMPLEMENTATION OF THE REST OF YOUR PROCESSOR
  -- TODO: Implement the rest of your processor below this comment!  

  -- PROGRAM COUNTER INSTANTIATION
  pc_inst : ProgramCounter
    port map(
      i_CLK => iCLK,
      i_RST => iRST,
      PCin  => s_NextPC,
      PCout => s_NextInstAddr  -- Output connected to instruction memory address
    );

  -- PC + 4 Adder
  s_PCPlus4 <= std_logic_vector(unsigned(s_NextInstAddr) + 4);

  -- CONTROL UNIT INSTANTIATION
  Control_Unit : controlunit
    port map(
      opcode    => s_Inst(31 downto 26),
      func      => s_Inst(5 downto 0),
      regDst    => s_RegDst,
      jump      => s_Jump,
      jal       => s_Jal,
      jr        => s_Jr,
      branch    => s_Branch,
      branchnot => s_BranchNot,
      memRead   => s_MemRead,
      memToReg  => s_MemToReg,
      ALUOp     => s_ALUOp,
      memWrite  => s_MemWrite,
      regWrite  => s_RegWrite,
      ALUSrc    => s_ALUSrc,
      signExt   => s_signExt
    );

  -- REGISTER FILE INSTANTIATION
  Reg_File : RegisterFile
    port map(
      i_Clk       => iCLK,
      i_Rst       => iRST,
      i_ReadReg1  => s_Inst(25 downto 21),  -- rs
      i_ReadReg2  => s_Inst(20 downto 16),  -- rt
      i_WriteReg  => s_RegWrAddr,           -- From Mux_RegDst
      i_WriteData => s_RegWrData,           -- From Mux_MemToReg
      i_RegWrite  => s_RegWr,               -- s_RegWr connected to regWrite
      o_ReadData1 => s_ReadData1,
      o_ReadData2 => s_ReadData2
    );

  -- MUX FOR REG DST
  Mux_RegDst : mux2t1_N
    generic map(N => 5)
    port map(
      i_S  => s_RegDst,
      i_D0 => s_Inst(20 downto 16),  -- rt
      i_D1 => s_Inst(15 downto 11),  -- rd
      o_O  => s_RegWrAddr
    );

  -- SIGN EXTENDER
  Sign_Extender : Extender
    port map(
      i_S => s_Inst(15 downto 0),
      o_S => s_SignExtImm,
      signExt => s_signExt
    );

  -- ALU CONTROL UNIT (Assuming ALU control is handled within ALU component)

  -- MUX FOR ALU SOURCE B
  Mux_ALUSrcB : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_ALUSrc,
      i_D0 => s_ReadData2,
      i_D1 => s_SignExtImm,
      o_O  => s_ALUInputB
    );

  -- ALU INSTANTIATION
  ALU_Inst : ALU
    generic map(N => 32)
    port map(
      i_Clk   => iCLK,
      i_A     => s_ReadData1,
      i_B     => s_ALUInputB,
      instr   => s_Inst,
      ALUOp   => s_ALUOp,
      o_Sum   => s_ALUResult,
      o_zero  => s_Zero,
      o_Ovr   => s_Ovfl   -- Overflow signal connected here
    );

  -- Data Memory Address and Data
  s_DMemAddr <= s_ALUResult;
  s_DMemData <= s_ReadData2;  -- For store instructions

  -- DATA MEMORY WRITE ENABLE
  s_DMemWr <= s_MemWrite;

  -- MUX FOR MEM TO REG
  Mux_MemToReg : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_MemToReg,
      i_D0 => s_ALUResult,
      i_D1 => s_DMemOut,
      o_O  => s_RegWrData
    );

  -- REGISTER WRITE ENABLE
  s_RegWr <= s_RegWrite;

  -- SHIFT LEFT 2 COMPONENT FOR BRANCH ADDRESS CALCULATION
  Shift_Left_2_Imm : barrel_shifter
    port map(
        i_clk   => iCLK, -- Clock input
        i_I     => s_SignExtImm, -- 32 bit input value
        i_S     => "00010", -- bit shift amount
        i_A     => '0', -- 0 is logic, 1 is arithmetic
        i_D     => '0', -- controls direction 0 is left, 1 is right
        o_O     => s_SignExtImmShifted -- 32 bit output
    );

  -- BRANCH TARGET ADDRESS CALCULATION
  s_BranchTarget <= std_logic_vector(unsigned(s_PCPlus4) + unsigned(s_SignExtImmShifted));

  -- BRANCH DECISION
  s_BranchTaken <= (s_Branch and s_Zero) or (s_BranchNot and not s_zero);

  -- MUX FOR BRANCH
  Mux_Branch : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_BranchTaken,
      i_D0 => s_PCPlus4,
      i_D1 => s_BranchTarget,
      o_O  => s_PCBranchMux
    );

  -- SHIFT LEFT 2 FOR JUMP ADDRESS CALCULATION
  Shift_Left_2_Inst : barrel_shifter
    port map(
        i_clk   => iCLK, -- Clock input
        i_I     => ("000000" & s_Inst(25 downto 0)), -- 32 bit input value
        i_S     => "00010", -- bit shift amount
        i_A     => '0', -- 0 is logic, 1 is arithmetic
        i_D     => '0', -- controls direction 0 is left, 1 is right
        o_O     => s_InstructionShifted -- 32 bit output
    );

  -- JUMP ADDRESS
  s_JumpAddr <= s_PCPlus4(31 downto 28) & s_InstructionShifted(27 downto 0);

  Mux_JR : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_Jr,
      i_D0 => s_PCBranchMux,
      i_D1 => s_ReadData1,
      o_O  => s_jrAddr
    );


  -- MUX FOR JUMP
  Mux_Jump : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_Jump,
      i_D0 => s_jrAddr,
      i_D1 => s_JumpAddr,
      o_O  => s_NextPC
    );

  -- ALU Output
  oALUOut <= s_ALUResult;

end structure;
