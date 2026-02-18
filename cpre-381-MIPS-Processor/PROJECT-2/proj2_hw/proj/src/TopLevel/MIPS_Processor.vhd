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


library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;  -- Added for arithmetic operations

library work;
use work.MIPS_types.all;

entity MIPS_Processor is
  generic(N : integer := DATA_WIDTH);
  port(iCLK            : in std_logic;
       iRST            : in std_logic;
       iInstLd         : in std_logic;
       iInstAddr       : in std_logic_vector(N-1 downto 0);
       iInstExt        : in std_logic_vector(N-1 downto 0);
       oALUOut         : out std_logic_vector(N-1 downto 0)); -- TODO: Hook this up to the output of the ALU. It is important for synthesis that you have this output that can effectively be impacted by all other components so they are not optimized away.

end  MIPS_Processor;


architecture mixed of MIPS_Processor is

  -- Required data memory signals
  signal s_DMemWr       : std_logic; -- TODO: use this signal as the final active high data memory write enable signal
  signal s_DMemAddr     : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory address input
  signal s_DMemData     : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory data input
  signal s_DMemOut      : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the data memory output
  signal s_DMemOut2      : std_logic_vector(N-1 downto 0);
 
  -- Required register file signals 
  signal s_RegWr        : std_logic; -- TODO: use this signal as the final active high write enable input to the register file
  signal s_RegWrAddr    : std_logic_vector(4 downto 0); -- TODO: use this signal as the final destination register address input
  signal s_RegWrAddr1    : std_logic_vector(4 downto 0);
  signal s_RegWrAddr2    : std_logic_vector(4 downto 0);
  signal s_RegWrAddr3    : std_logic_vector(4 downto 0);
  signal s_RegWrAddr4    : std_logic_vector(4 downto 0);
  signal s_IDEXRegWrAddr4 : std_logic_vector(4 downto 0);
  signal s_RegWrData    : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory data input

  -- Required instruction memory signals
  signal s_IMemAddr     : std_logic_vector(N-1 downto 0); -- Do not assign this signal, assign to s_NextInstAddr instead
  signal s_NextInstAddr : std_logic_vector(N-1 downto 0); -- TODO: use this signal as your intended final instruction memory address input.
  signal s_Inst         : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the instruction signal 

  -- Required halt signal -- for simulation
  signal s_Halt         : std_logic;  -- TODO: this signal indicates to the simulation that intended program execution has completed. (Opcode: 01 0100)

  -- Required overflow signal -- for overflow exception detection
  signal s_Ovfl         : std_logic;  -- TODO: this signal indicates an overflow exception would have been initiated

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

  component NbitAdder is
    generic(N : integer := 32);
    port(i_Cin          : in std_logic;
         i_A            : in std_logic_vector(N-1 downto 0);
         i_B            : in std_logic_vector(N-1 downto 0);
         o_S            : out std_logic_vector(N-1 downto 0);
         o_Cout         : out std_logic);
  end component;

  component NbitAddSub is
     generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
     port(addsub         : in std_logic;
          i_A            : in std_logic_vector(N-1 downto 0);
          i_B            : in std_logic_vector(N-1 downto 0);
          o_S            : out std_logic_vector(N-1 downto 0);
          o_Cout         : out std_logic;
          o_of           : out std_logic);
  end component;

  component  mux2t1 is
     port(
        i_S  : in  std_logic;  -- Select signal
        i_D0 : in  std_logic;  -- Input 0
        i_D1 : in  std_logic;  -- Input 1
        o_O  : out std_logic   -- Output
      );
  end component;

  component ProgramCounter is
    port(i_CLK  : in std_logic;     -- Clock input
         i_RST  : in std_logic;
         i_WE   : in std_logic;
         PCin   : in std_logic_vector(31 downto 0); -- Updated value coming in
         PCout  : out std_logic_vector(31 downto 0));  -- Currently stored value

  end component;

  component mux2t1_N is
    generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
    port(i_S          : in std_logic;		--select bit
         i_D0         : in std_logic_vector(N-1 downto 0);  --input 1
         i_D1         : in std_logic_vector(N-1 downto 0);  --input 2
         o_O          : out std_logic_vector(N-1 downto 0));  --output result

  end component;

  component ALU is
    Generic (N: integer := 32);  -- Parameter to define the bit-width (default is 32 bits).
    port(
      i_Clk : in std_logic;
      i_A  : in std_logic_vector(N-1 downto 0);  -- Operand A input.
      i_B  : in std_logic_vector(N-1 downto 0);  -- Operand B input.
      instr : in std_logic_vector(N-1 downto 0);
      ALUOp  : in std_logic_vector(3 downto 0);    -- Select operation
      o_Sum : out std_logic_vector(N-1 downto 0); -- Output 
      o_Ovr : out std_logic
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

  component Extender is
  port(signExt      : in std_logic;
       i_S          : in std_logic_vector(15 downto 0);
       o_S          : out std_logic_vector(31 downto 0));

  end component;

  component controlunit is
    port(
         opcode      : in std_logic_vector(5 downto 0);
         func        : in std_logic_vector(5 downto 0);
         regDst      : out std_logic;
         jump        : out std_logic;
         jal         : out std_logic;
         jr          : out std_logic;
         branch      : out std_logic;
         branchnot   : out std_logic;
         memRead     : out std_logic;
         memToReg    : out std_logic;
         ALUOp       : out std_logic_vector(3 downto 0);
         ALUSrc      : out std_logic;
         signExt     : out std_logic;
         memWrite    : out std_logic;
         regWrite    : out std_logic;
         IRWrite     : out std_logic;
	 PCWrite     : out std_logic;
	 IFFlush     : out std_logic 
    );
  end component;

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

  component bitShift2 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
	);
  end component;

  component DecodeExecute is
    generic(N : integer := 32);
    port(i_CLK        : in std_logic;     -- Clock input
         i_RST        : in std_logic;     -- Reset input
         i_WE         : in std_logic;     -- Write enable input
         i_ReadData1  : in std_logic_vector(N-1 downto 0); 
         i_ReadData2  : in std_logic_vector(N-1 downto 0);  
         i_BrSigned   : in std_logic_vector(N-1 downto 0);
         i_instr      : in std_logic_vector(31 downto 0);
         i_PCNext     : in std_logic_vector(31 downto 0);
         i_RegDst     : in std_logic_vector(4 downto 0);
         i_PCSrc      : in std_logic;
         i_CtrlWB     : in std_logic_vector(3 downto 0);
         i_CtrlM      : in std_logic_vector(1 downto 0);
         i_CtrlEX     : in std_logic_vector(7 downto 0); 
         o_ReadData1  : out std_logic_vector(N-1 downto 0);
         o_ReadData2  : out std_logic_vector(N-1 downto 0);
         o_BrSigned   : out std_logic_vector(N-1 downto 0);
         o_instrOut   : out std_logic_vector(31 downto 0);
         o_PCNext     : out std_logic_vector(31 downto 0);
         o_RegDst     : out std_logic_vector(4 downto 0);
         o_PCSrc      : out std_logic;
         o_CtrlWB     : out std_logic_vector(3 downto 0);
         o_CtrlM      : out std_logic_vector(1 downto 0);
         o_CtrlEX     : out std_logic_vector(7 downto 0));
       
  end component;

  component MemoryWriteback is
    generic(N : integer := 32);
    port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_dmem	    : in std_logic_vector(N-1 downto 0);
       i_ALUOut	    : in std_logic_vector(N-1 downto 0);
       i_RegDst     : in std_logic_vector(4 downto 0);
       i_instr      : in std_logic_vector(31 downto 0);
       i_CtrlWB     : in std_logic_vector(3 downto 0);
       o_dmem       : out std_logic_vector(N-1 downto 0);  
       o_ALUOut	    : out std_logic_vector(N-1 downto 0);
       o_RegDst     : out std_logic_vector(4 downto 0);
       o_instr      : out std_logic_vector(31 downto 0);
       o_CtrlWB     : out std_logic_vector(3 downto 0));
       
  end component; 

  component FetchDecode is
    generic(N : integer := 32);
    port(i_CLK        : in std_logic;     -- Clock input
         i_RST        : in std_logic;     -- Reset input
         i_WE         : in std_logic;     -- Write enable input
         i_Adder      : in std_logic_vector(N-1 downto 0);
         i_Instr      : in std_logic_vector(N-1 downto 0);     -- Data value input
         o_Adder      : out std_logic_vector(N-1 downto 0);   -- Data value output
         o_Instr      : out std_logic_vector(N-1 downto 0));

  end component;

  component ExecuteMemory is
    generic(N : integer := 32);
    port(i_CLK        : in std_logic;     -- Clock input
         i_RST        : in std_logic;     -- Reset input
         i_WE         : in std_logic;     -- Write enable input
         i_ALU	      : in std_logic_vector(N-1 downto 0);
         i_Mux1       : in std_logic_vector(N-1 downto 0); 
         i_PCNext     : in std_logic_vector(31 downto 0);
         i_RegDst     : in std_logic_vector(4 downto 0);
         i_PCSrc      : in std_logic;
         i_instr      : in std_logic_vector(31 downto 0);
         i_CtrlWB     : in std_logic_vector(3 downto 0);
         i_CtrlM      : in std_logic_vector(1 downto 0);
         o_ALU        : out std_logic_vector(N-1 downto 0);  
         o_Mux1       : out std_logic_vector(N-1 downto 0);
         o_PCNext     : out std_logic_vector(31 downto 0);
         o_RegDst     : out std_logic_vector(4 downto 0);
         o_PCSrc      : out std_logic;
         o_instr      : out std_logic_vector(31 downto 0);
         o_CtrlWB     : out std_logic_vector(3 downto 0);
         o_CtrlM      : out std_logic_vector(1 downto 0));
       
  end component;

  component HazardDetectionUnit is
    port(
        -- Inputs
        IFIDRs       : in std_logic_vector(4 downto 0);
        IFIDRt       : in std_logic_vector(4 downto 0);
        IDEXRt       : in std_logic_vector(4 downto 0);
        IDEXMemRead  : in std_logic;
        -- Outputs
        PCWrite      : out std_logic;
        IFIDWrite    : out std_logic;
        Stall        : out std_logic
    );
  end component;

  component ForwardingUnit is
    port(
	i_IFIDInstr     : in std_logic_vector(31 downto 0);
        i_IDEXInstr     : in std_logic_vector(31 downto 0);
        i_EXMEMInstr     : in std_logic_vector(31 downto 0);
        i_MEMWBInstr     : in std_logic_vector(31 downto 0);
	i_CTRLWB1	: in std_logic_vector(3 downto 0);
	i_CTRLWB2	: in std_logic_vector(3 downto 0); -- EX/MEM WriteBack control signal 
	i_CTRLWB3	: in std_logic_vector(3 downto 0); -- MEM/WB WriteBack control signal
	o_ForwardMuxA	: out std_logic_vector(1 downto 0);
	o_ForwardMuxB	: out std_logic_vector(1 downto 0);
	o_ForwardBranchRs : out std_logic_vector(1 downto 0);
	o_ForwardBranchRt : out std_logic_vector(1 downto 0)
    );
  end component;

  component mux3t1_N is 
		generic(N : integer := 32);
		port( i_S          : in std_logic_vector(1 downto 0);
		      i_D0         : in std_logic_vector(N-1 downto 0);
		      i_D1         : in std_logic_vector(N-1 downto 0);
		      i_D2         : in std_logic_vector(N-1 downto 0);
		      o_O          : out std_logic_vector(N-1 downto 0));
  end component;

  component Syscall_Handler is
  port(	
       	i_syscall        : in std_logic;
       	i_RegData       : in std_logic_vector(31 downto 0);
	i_functionReg   : in std_logic_vector(31 downto 0);
	i_Halt		: in std_logic;
       	o_Halt		: out std_logic
       );
end component;

  -- TODO: You may add any additional signals or components your implementation 
  --       requires below this comment
  -- ADDITIONAL SIGNAL DECLARATIONS
  signal s_RegDst     : std_logic;
  signal s_Jump       : std_logic;
  signal s_Jal        : std_logic;
  signal s_Jr         : std_logic;
  signal s_Branch     : std_logic;
  signal s_MemRead    : std_logic;
  signal s_MemToReg   : std_logic;
  signal s_ALUOp      : std_logic_vector(3 downto 0);
  signal s_MemWrite   : std_logic;
  signal s_RegWrite   : std_logic;
  signal s_ALUSrc     : std_logic;

  signal s_ReadData1  : std_logic_vector(31 downto 0);
  signal s_IDEXReadData1  : std_logic_vector(31 downto 0);
  signal s_ReadData2  : std_logic_vector(31 downto 0);
  signal s_IDEXReadData2  : std_logic_vector(31 downto 0);

  signal s_ALUInputB  : std_logic_vector(31 downto 0);
  signal s_ALUInputBOut  : std_logic_vector(31 downto 0);
  signal s_ALUResult  : std_logic_vector(31 downto 0);
  signal s_ALUResultOut  : std_logic_vector(31 downto 0);
  signal s_ALUResultOut2  : std_logic_vector(31 downto 0);
  signal s_Zero       : std_logic;

  signal s_SignExtImm : std_logic_vector(31 downto 0);
  signal s_SignExtImm1 : std_logic_vector(31 downto 0);
  signal s_IDEXSignExtImm1 : std_logic_vector(31 downto 0);

  signal s_PCPlus4    : std_logic_vector(31 downto 0);
  signal s_PCPlus8    : std_logic_vector(31 downto 0);
  signal s_BranchTarget : std_logic_vector(31 downto 0);
  signal s_BranchTaken  : std_logic;
  signal s_SignExtImmShifted : std_logic_vector(31 downto 0);
  signal s_PCBranchMux : std_logic_vector(31 downto 0);
  signal s_JumpAddr    : std_logic_vector(31 downto 0);
  signal s_PCNext      : std_logic_vector(31 downto 0);
  signal s_PCNext1     : std_logic_vector(31 downto 0);
  signal s_IDEXPCNext1 : std_logic_vector(31 downto 0);
  signal s_PCNext2     : std_logic_vector(31 downto 0);
  signal s_PCNext3     : std_logic_vector(31 downto 0);
  signal s_IRWrite     : std_logic;
  signal s_IFFlush     : std_logic;
  signal s_AdderOut    : std_logic_vector(31 downto 0);
  signal s_InstrOut    : std_logic_vector(31 downto 0);
  signal s_IDEXInstrOut : std_logic_vector(31 downto 0);
  signal s_InstrOut2   : std_logic_vector(31 downto 0);
  signal s_InstrOut3   : std_logic_vector(31 downto 0);
  signal s_InstrOut4   : std_logic_vector(31 downto 0);
  signal s_cOut        : std_logic;
  signal s_ReadDataOut1 : std_logic_vector(31 downto 0);
  signal s_ReadDataOut2 : std_logic_vector(31 downto 0);
  signal s_SignExtImmOut : std_logic_vector(31 downto 0);
  signal s_signExt      : std_logic;
  
  signal s_InstructionShifted : std_logic_vector(31 downto 0);
  signal s_ijsh    : std_logic_vector(31 downto 0);
  signal s_CtrlWB  : std_logic_vector(3 downto 0);
  signal s_CtrlM   : std_logic_vector(1 downto 0);
  signal s_CtrlEX  : std_logic_vector(7 downto 0);
  signal s_CtrlWB1 : std_logic_vector(3 downto 0);
  signal s_CtrlM1  : std_logic_vector(1 downto 0);
  signal s_CtrlEX1 : std_logic_vector(7 downto 0);
  signal s_CtrlWB2 : std_logic_vector(3 downto 0);
  signal s_CtrlM2  : std_logic_vector(1 downto 0);
  signal s_CtrlWB3 : std_logic_vector(3 downto 0);
  signal s_IDEXWB : std_logic_vector(3 downto 0);
  signal s_IDEXMEM  : std_logic_vector(1 downto 0);
  signal s_IDEXEX  : std_logic_vector(7 downto 0);
  signal s_PCorBr  : std_logic_vector(31 downto 0);
  signal s_PCorBRorJ : std_logic_vector(31 downto 0);
  signal s_Clk     : std_logic;
  signal s_ClkNot  : std_logic;
  signal s_IRRst   : std_logic;
  signal s_PCSrc   : std_logic := '0';
  signal s_PCSrc1  : std_logic := '0';
  signal s_IDEXPCSrc1 : std_logic;
  signal s_PCSrc2  : std_logic := '0';
  signal s_branchnot : std_logic;
  signal s_FlushTemp : std_logic;

--HDU signals
  signal s_IFIDRs 	: std_logic_vector(4 downto 0);
  signal s_IFIDRt 	: std_logic_vector(4 downto 0);
  signal s_IDEXRt 	: std_logic_vector(4 downto 0);
  signal s_IDEXMemRead  : std_logic;
  signal s_PCWrite_HDU	: std_logic;
  signal s_PCWrite_CU   : std_logic;
  signal s_PCWrite      : std_logic;
  signal s_IFIDWrite_HDU: std_logic;
  signal s_IFIDWrite	: std_logic;
  signal s_Stall	: std_logic;
  signal s_PCPlus4Temp  : std_logic_vector(31 downto 0);
  signal s_InstTemp	: std_logic_vector(31 downto 0);

-- ForwardingUnit Signals
  signal s_selForwardMuxA : std_logic_vector(1 downto 0);
  signal s_selForwardMuxB : std_logic_vector(1 downto 0);
  signal s_ALUSrcA 	  : std_logic_vector(31 downto 0);
  signal s_ALUSrcB	  : std_logic_vector(31 downto 0);

--SYSCALL SIGNALS--

  signal s_syscall : std_logic;
  signal s_InstrTemp : std_logic_vector(31 downto 0);
  signal s_HaltTemp : std_logic_vector(0 downto 0);
  signal s_HaltTemp2 : std_logic_vector(0 downto 0);
  signal s_CtrlWBTemp : std_logic_vector(0 downto 0);
  signal s_BranchRs : std_logic_vector(31 downto 0);
  signal s_BranchRt : std_logic_vector(31 downto 0);
  signal s_selBranchRs : std_logic_vector(1 downto 0);
  signal s_selBranchRt : std_logic_vector(1 downto 0);

begin
  
  s_Clk <= (not s_Halt) and iCLK;
  s_ClkNot <= not s_Clk;
  -- TODO: This is required to be your final input to your instruction memory. This provides a feasible method to externally load the memory module which means that the synthesis tool must assume it knows nothing about the values stored in the instruction memory. If this is not included, much, if not all of the design is optimized out because the synthesis tool will believe the memory to be all zeros.

  -- TODO: Ensure that s_Halt is connected to an output control signal produced from decoding the Halt instruction (Opcode: 01 0100)
  -- TODO: Ensure that s_Ovfl is connected to the overflow output of your ALU

  -- TODO: Implement the rest of your processor below this comment! 
  s_Ovfl <= '0';
  s_Halt <= s_CtrlWB3(2);

  -- BEGIN IMPLEMENTATION OF THE REST OF YOUR PROCESSOR
  -- TODO: Implement the rest of your processor below this comment!  

   process(s_CtrlEX1(7), iRST)
   begin 
     if s_CtrlEX1(7) = '1' then
	s_IRRst <= '1';
     elsif iRST = '1' then
	s_IRRst <= '1';
     else
        s_IRRst <= '0';
     end if;
   end process;
  
  Mux_PCFeedback : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_CtrlEX1(6),
      i_D0 => s_PCPlus4,
      i_D1 => s_PCNext2,
      o_O  => s_PCNext3
    );

  -- PROGRAM COUNTER INSTANTIATION
  pc_inst : ProgramCounter
    port map(
      i_CLK => s_Clk,
      i_RST => iRST, 
      i_WE  => s_PCWrite,
      PCin  => s_PCNext3,
      PCout => s_NextInstAddr  -- Output connected to instruction memory address
    );

  with iInstLd select
    s_IMemAddr <= s_NextInstAddr when '0',
      iInstAddr when others;


  IMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => s_Clk,
             addr => s_IMemAddr(11 downto 2),
             data => iInstExt,
             we   => iInstLd,
             q    => s_Inst);
  

  -- PC + 4 Adder
  s_PCPlus4 <= std_logic_vector(unsigned(s_NextInstAddr) + 4);

  s_PCPlus8 <= std_logic_vector(unsigned(s_AdderOut) + 4);


  s_CtrlEX(0) <= s_ALUSrc;
  s_CtrlEX(4 downto 1) <= s_ALUOp;
  s_CtrlEX(5) <= s_IRWrite;
  s_CtrlEX(6) <= s_PCSrc;
  s_CtrlEX(7)<= s_IFFlush and s_PCSrc;

  s_CtrlM(0)  <= s_memRead;
  s_CtrlM(1)  <= s_memWrite;

  s_CtrlWB(0) <= s_memToReg;
  s_CtrlWB(1) <= s_regDst;
  s_HaltTemp(0) <= '1' when s_InstrOut(31 downto 26) = "010100" else '0';


-------IFID-------------------------------------------------------------------------------------------------------------
--
--Mux_FetchInst : mux2t1_N
 --   generic map(N => 32)
  --  port map(
  --    i_S  => s_IRRst,
  --    i_D0 => s_InstTemp,
  --    i_D1 => x"00000000",
 --     o_O  => s_Inst
 --   );

--Mux_FetchAddr : mux2t1_N
  --  generic map(N => 32)
  --  port map(
   --   i_S  => s_IRRst,
  --    i_D0 => s_PCPlus4Temp,
   --   i_D1 => x"00000000",
   --   o_O  => s_PCPlus4
  --  );
--
  IFID : FetchDecode 
    generic map(N => 32)
    port map(
         i_CLK        => s_Clk,
         i_RST        => s_IRRst,
         i_WE         => s_IFIDWrite,
         i_Adder      => s_PCPlus4,
         i_Instr      => s_Inst,  
         o_Adder      => s_AdderOut,
         o_Instr      => s_InstrOut
    );

      -- CONTROL UNIT INSTANTIATION
  Control_Unit : controlunit
     port map(
         opcode      => s_InstrOut(31 downto 26),
         func        => s_InstrOut(5 downto 0),
         regDst      => s_regDst,
         jump        => s_jump,
         jal         => s_jal,
         jr          => s_jr,
         branch      => s_branch,
         branchnot   => s_branchnot,
         memRead     => s_memRead,
         memToReg    => s_memToReg,
         ALUOp       => s_ALUOp,
         ALUSrc      => s_ALUSrc,
         signExt     => s_signExt,
         memWrite    => s_memWrite,
         regWrite    => s_regWrite,
         IRWrite     => s_IRWrite,
	 PCWrite     => s_PCWrite_CU,	
	 IFFlush     => s_IFFlush
    );

process(s_InstrOut, s_regWrite)
   begin 
     if s_InstrOut = x"00000000" then
	if s_regWrite = '1' then
	    s_CtrlWB(3) <= '0';
	end if;
     else
	s_CtrlWB(3) <= s_regWrite;
     end if;
   end process;

--SYSCALL HANDLER--

s_syscall <= '1' when (s_InstrOut(31 downto 26) = "000000" and s_InstrOut(5 downto 0) = "001100") else '0';

SysCallMux1 : mux2t1_N
generic map(N => 32)
    port map(
      i_S  => s_syscall,
      i_D0 => s_InstrOut,
      i_D1 => x"0044000C",
      o_O  => s_InstrTemp
    );


SysHandler : Syscall_Handler
    port map(
       	i_syscall   	=> s_syscall,     
       	i_RegData    	=> s_ReadData2,   
	i_functionReg   => s_ReadData1,
	i_Halt		=> s_HaltTemp(0),
       	o_Halt		=> s_HaltTemp2(0)
       );

SysCallMux2 : mux2t1_N
generic map(N => 1)
    port map(
      i_S  => s_syscall,
      i_D0 => s_HaltTemp,
      i_D1 => s_HaltTemp2,
      o_O  => s_CtrlWBTemp
    );
s_CtrlWB(2) <= s_CtrlWBTemp(0);

--End SYSCALL HANDLER--


  -- REGISTER FILE INSTANTIATION
  Reg_File : RegisterFile
    port map(
      i_Clk       => s_ClkNot,
      i_Rst       => iRST,
      i_ReadReg1  => s_InstrTemp(25 downto 21),  -- rs
      i_ReadReg2  => s_InstrTemp(20 downto 16),  -- rt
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
      i_S  => s_CtrlWB(1),
      i_D0 => s_InstrOut(20 downto 16),  -- rt
      i_D1 => s_InstrOut(15 downto 11),  -- rd
      o_O  => s_RegWrAddr3
    );

  -- SIGN EXTENDER
  Sign_Extender : Extender
    port map(
      signExt => s_signExt,
      i_S => s_InstrOut(15 downto 0),
      o_S => s_SignExtImm
    );

  -- SHIFT LEFT 2 COMPONENT FOR BRANCH ADDRESS CALCULATION
   bShift1 : bitShift2
    port map(
      i_I => s_SignExtImm,
      i_D => '0',
      i_A => '0',
      i_en => '1',
      o_O => s_SignExtImmShifted
    );

   IFIDAdder : NbitAdder
    generic map(N => 32)
    port map(
         i_Cin  => '0',
         i_A    => s_SignExtImmShifted,
         i_B    => s_AdderOut,
         o_S    => s_BranchTarget,
         o_Cout => s_cOut);

     --ZERO CALCULATION
   process(s_ReadData1, s_ReadData2, s_InstrOut,s_BranchRs, s_BranchRt)
   begin 
     if s_BranchRs = s_BranchRt then
	s_Zero <= '1';
     else
	s_Zero <= '0';
     end if;
   end process;

     -- BRANCH DECISION
   s_BranchTaken <= (s_Branch and s_Zero) or (s_branchnot and not s_Zero);


     -- JUMP ADDRESS
  s_ijsh(31 downto 26) <= "000000";
  s_ijsh(25 downto 0) <= s_InstrOut(25 downto 0);
  -- JUMP ADDRESS CALCULATION (Shift left 2 bits)
  bShift2 : bitShift2
    port map(
      i_I => s_ijsh,
      i_D  => '0',
      i_A  => '0',
      i_en => '1',
      o_O => s_InstructionShifted
    );
   s_JumpAddr(31 downto 28) <= s_PCPlus4(31 downto 28); 
   s_JumpAddr(27 downto 0) <= s_InstructionShifted(27 downto 0);
     -- if branch taken = 1, branch target, otherwise pc + 4
   Mux_Branch : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_BranchTaken,
      i_D0 => s_AdderOut,
      i_D1 => s_BranchTarget,
      o_O  => s_PCorBr
    );


   Mux_Jump : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_Jump,
      i_D0 => s_PCorBr,
      i_D1 => s_JumpAddr,
      o_O  => s_PCorBRorJ
    );

   Mux_JalReg : mux2t1_N
    generic map(N => 5)
    port map(
      i_S  => s_jal,
      i_D0 => s_RegWrAddr3,
      i_D1 => "11111",
      o_O  => s_RegWrAddr4
    );

   Mux_Jal : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_jal,
      i_D0 => s_SignExtImm,
      i_D1 => s_AdderOut,
      o_O  => s_SignExtImm1
    );
   
  Mux_JR : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_Jr,
      i_D0 => s_PCorBRorJ,
      i_D1 => s_ReadData1,
      o_O  => s_PCNext1
    );

  --Determines what instruction PC gets/if it can
  
  	s_PCSrc <= s_Jr or s_BranchTaken or s_Jump;

                  

--------IDEX------------------------------------------------------------------------------------------------------------
  -- ALU CONTROL UNIT (Assuming ALU control is handled within ALU component)

  MUX_CTRLWB : mux2t1_N --
    generic map(N => 4)
    port map(
      i_S  => s_Stall,
      i_D0 => s_CtrlWB,
      i_D1 => "0000",
      o_O  => s_IDEXWB
    );

  MUX_CTRLMEM : mux2t1_N --
    generic map(N => 2)
    port map(
      i_S  => s_Stall,
      i_D0 => s_CtrlM,
      i_D1 => "00",
      o_O  => s_IDEXMEM
    );

  MUX_CTRLEX : mux2t1_N -- 
    generic map(N => 8)
    port map(
      i_S  => s_Stall,
      i_D0 => s_CtrlEX,
      i_D1 => "00000000",
      o_O  => s_IDEXEX
    );

  MUX_IDEXRD1 : mux2t1_N --
    generic map(N => 32)
    port map(
      i_S  => s_Stall,
      i_D0 => s_ReadData1,
      i_D1 => x"00000000",
      o_O  => s_IDEXReadData1
    );

  MUX_IDEXRD2 : mux2t1_N --
    generic map(N => 32)
    port map(
      i_S  => s_Stall,
      i_D0 => s_ReadData2,
      i_D1 => x"00000000",
      o_O  => s_IDEXReadData2
    );

  MUX_IDEXSEImm : mux2t1_N --
    generic map(N => 32)
    port map(
      i_S  => s_Stall,
      i_D0 => s_SignExtImm1,
      i_D1 => x"00000000",
      o_O  => s_IDEXSignExtImm1
    );

  MUX_IDEXInstr : mux2t1_N --
    generic map(N => 32)
    port map(
      i_S  => s_Stall,
      i_D0 => s_InstrOut,
      i_D1 => x"00000000",
      o_O  => s_IDEXInstrOut
    );

  MUX_IDEXPCNext : mux2t1_N --
    generic map(N => 32)
    port map(
      i_S  => s_Stall,
      i_D0 => s_PCNext1,
      i_D1 => x"00000000",
      o_O  => s_IDEXPCNext1
    );

  MUX_IDEXRegWrAddr : mux2t1_N --
    generic map(N => 5)
    port map(
      i_S  => s_Stall,
      i_D0 => s_RegWrAddr4,
      i_D1 => "00000",
      o_O  => s_IDEXRegWrAddr4
    );

  MUX_IDEXPcSrc : mux2t1 --
    port map(
      i_S  => s_Stall,
      i_D0 => s_PCSrc1,
      i_D1 => '0',
      o_O  => s_IDEXPCSrc1
    );


  IDEX : DecodeExecute
    generic map(N => 32)
    port map(
	 i_CLK        => s_Clk,
         i_RST        => iRST,
         i_WE         => s_IRWrite,
         i_ReadData1  => s_ReadData1,
         i_ReadData2  => s_ReadData2,
         i_BrSigned   => s_SignExtImm1,
         i_instr      => s_InstrOut,
         i_PCNext     => s_PCNext1,
         i_RegDst     => s_RegWrAddr4,
         i_PCSrc      => s_PCSrc1,
         i_CtrlWB     => s_IDEXWB,
         i_CtrlM      => s_IDEXMEM,
         i_CtrlEX     => s_IDEXEX,
         o_ReadData1  => s_ReadDataOut1,
         o_ReadData2  => s_ReadDataOut2,
         o_BrSigned   => s_SignExtImmOut,
         o_instrOut   => s_InstrOut2,
         o_PCNext     => s_PCNext2,
         o_RegDst     => s_RegWrAddr1,
         o_PCSrc      => s_PCSrc1,
         o_CtrlWB     => s_CtrlWB1,
         o_CtrlM      => s_CtrlM1,
         o_CtrlEX     => s_CtrlEX1);
       
  -- MUX FOR ALU SOURCE B
  Mux_ALUSrcB : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_CtrlEX1(0),
      i_D0 => s_ReadDataOut2,
      i_D1 => s_SignExtImmOut,
      o_O  => s_ALUInputB
    );

  -- ALU INSTANTIATION
  ALU_Inst : ALU
    generic map(N => 32)
    port map(
      i_Clk   => s_Clk,
      i_A     => s_ALUSrcA,
      i_B     => s_ALUSrcB,
      instr   => s_InstrOut2,
      ALUOp   => s_CtrlEX1(4 downto 1),
      o_Sum   => s_ALUResult,
      o_Ovr   => s_Ovfl
    );


---------EXMEM----------------------------------------------------------------------------------------------------------
  EXMEM : ExecuteMemory 
      generic map(N => 32)
      port map(i_CLK        => s_Clk,
      	       i_RST        => iRST,
               i_WE         => s_IRWrite,
               i_ALU	    => s_ALUResult,
               i_Mux1       => s_ReadDataOut2,
               i_PCNext     => s_PCNext2,
               i_RegDst     => s_RegWrAddr1,
               i_PCSrc      => s_PCSrc1,
               i_instr      => s_InstrOut2,
               i_CtrlWB     => s_CtrlWB1,
               i_CtrlM      => s_CtrlM1,
               o_ALU        => s_ALUResultOut,
               o_Mux1       => s_ALUInputBOut,
               o_PCNext     => s_PCNext,
               o_RegDst     => s_RegWrAddr2,
               o_PCSrc      => s_PCSrc2,
               o_instr      => s_InstrOut3,
               o_CtrlWB     => s_CtrlWB2,
               o_CtrlM      => s_CtrlM2);

 -- Data Memory Address and Data
  s_DMemAddr <= s_ALUResultOut;
  s_DMemData <= s_ALUInputBOut;  -- For store instructions

  -- DATA MEMORY WRITE ENABLE
  s_DMemWr <= s_CtrlM2(1);

  DMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => s_Clk,
             addr => s_DMemAddr(11 downto 2),
             data => s_DMemData,
             we   => s_DMemWr,
             q    => s_DMemOut);


----------MEMWB---------------------------------------------------------------------------------------------------------

MEMWB : MemoryWriteback
  generic map(N => 32)
  port map(i_CLK        => s_Clk,
           i_RST        => iRST,
           i_WE         => s_IRWrite,
           i_dmem	=> s_DMemOut,
           i_ALUOut	=> s_ALUResultOut,
           i_RegDst     => s_RegWrAddr2,
           i_instr      => s_InstrOut3,
           i_CtrlWB     => s_CtrlWB2,
           o_dmem       => s_DMemOut2,
           o_ALUOut	=> s_ALUResultOut2,
           o_RegDst     => s_RegWrAddr,
           o_instr      => s_InstrOut4,
           o_CtrlWB     => s_CtrlWB3);


  -- MUX FOR MEM TO REG
  Mux_MemToReg : mux2t1_N
    generic map(N => 32)
    port map(
      i_S  => s_CtrlWB3(0),
      i_D0 => s_ALUResultOut2,
      i_D1 => s_DMemOut2,
      o_O  => s_RegWrData
    );

  -- REGISTER WRITE ENABLE
  s_RegWr <= s_CtrlWB3(3);




  -- ALU Output
  oALUOut <= s_ALUResult;



----------Hazard Detection---------------------------------------------------------------------------------------------------------
  

   HDU : HazardDetectionUnit
    port map(
        IFIDRs        => s_IFIDRs,
        IFIDRt        => s_IFIDRt,
        IDEXRt        => s_IDEXRt,
        IDEXMemRead   => s_IDEXMemRead,
        PCWrite       => s_PCWrite_HDU,
        IFIDWrite     => s_IFIDWrite_HDU,
        Stall         => s_Stall
    );

  -- IF/ID Stage (Instruction Fetch/Decode)
  s_IFIDRs        <= s_InstrOut(25 downto 21); -- rs field
  s_IFIDRt        <= s_InstrOut(20 downto 16); -- rt field
  s_IDEXRt   	  <= s_InstrOut2(20 downto 16);
  s_IDEXMemRead   <= s_CtrlM1(0);
  s_PCWrite <= s_PCWrite_HDU; 
  s_IFIDWrite <= s_IRWrite and s_IFIDWrite_HDU; 

  

  -- Stalled control signals
 -- s_CtrlWB_stall <= s_CtrlWB when s_Stall = '0' else s_CtrlWB1;
 -- s_CtrlM_stall  <= s_CtrlM when s_Stall = '0' else s_CtrlM1;
 -- s_CtrlEX_stall <= s_CtrlEX when s_Stall = '0' else s_Ctrl;

--  s_RegWr <= s_RegWrite;

---------------Forwarding Unit------------------------------------------------
ForwardingUnit_inst : ForwardingUnit
		port map(
			  i_IFIDInstr   => s_InstrOut,
     			  i_IDEXInstr   => s_InstrOut2,
        		  i_EXMEMInstr  => s_InstrOut3,
        		  i_MEMWBInstr  => s_InstrOut4, 
			  i_CTRLWB1	=> s_CtrlWB1,
			  i_CTRLWB2	=> s_CtrlWB2, -- EX/MEM WriteBack control signal 
			  i_CTRLWB3	=> s_CtrlWB3, -- MEM/WB WriteBack control signal
			  o_ForwardMuxA	=> s_selForwardMuxA,
			  o_ForwardMuxB	=> s_selForwardMuxB,
			  o_ForwardBranchRs => s_selBranchRs,
			  o_ForwardBranchRt => s_selBranchRt
   		 );

	ForwardMUXA_inst: mux3t1_N
		 generic map(N => 32)
	  	 port map(i_S  => s_selForwardMuxA,
     			  i_D0 => s_ReadDataOut1,
     			  i_D1 => s_RegWrData,
			  i_D2 => s_ALUResultOut, 	 -- EX/Mem outp
     		 	  o_O  => s_ALUSrcA      	 -- input A of ALU in the execute stage
   			 );

	ForwardMUXB_inst: mux3t1_N
		generic map(N => 32)
	  	 port map(i_S  => s_selForwardMuxB,
     			  i_D0 => s_ALUInputB,
     			  i_D1 => s_RegWrData,
			  i_D2 => s_ALUResultOut,
     		 	  o_O  => s_ALUSrcB       	-- input B of ALU in the execute stage
   			 );

	ForwardBranchRs_inst: mux3t1_N
		 generic map(N => 32)
	  	 port map(i_S  => s_selBranchRs,
     			  i_D0 => s_ReadData1,
     			  i_D1 => s_ALUResultOut,
			  i_D2 => s_ALUResult, 	
     		 	  o_O  => s_BranchRs     	
   			 );

	ForwardBranchRt_inst: mux3t1_N
		generic map(N => 32)
	  	 port map(i_S  => s_selBranchRt,
     			  i_D0 => s_ReadData2,
     			  i_D1 => s_ALUResultOut,
			  i_D2 => s_ALUResult,
     		 	  o_O  => s_BranchRt       	
   			 );

end mixed;

--