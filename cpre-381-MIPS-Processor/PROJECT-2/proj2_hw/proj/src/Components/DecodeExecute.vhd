library IEEE;
use IEEE.std_logic_1164.all;

entity DecodeExecute is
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
    --  i_WriteReg   : in std_logic_vector(4 downto 0);  -- new
    --  i_RegWrite   : in std_logic; -- new
      o_ReadData1  : out std_logic_vector(N-1 downto 0);
      o_ReadData2  : out std_logic_vector(N-1 downto 0);
      o_BrSigned   : out std_logic_vector(N-1 downto 0);
      o_instrOut   : out std_logic_vector(31 downto 0);
      o_PCNext     : out std_logic_vector(31 downto 0);
      o_RegDst     : out std_logic_vector(4 downto 0);
      o_PCSrc      : out std_logic;
      o_CtrlWB     : out std_logic_vector(3 downto 0);
      o_CtrlM      : out std_logic_vector(1 downto 0);
      o_CtrlEX     : out std_logic_vector(7 downto 0)
    --  o_WriteReg   : out std_logic_vector(4 downto 0); -- new
    --  o_RegWrite   : out std_logic --new 
  );
       

end DecodeExecute;

architecture structural of DecodeExecute is
  signal s_D    : std_logic;   
  signal s_Q    : std_logic;    

  component dffg is
  port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_D          : in std_logic;     -- Data value input
       o_Q          : out std_logic);   -- Data value output
  end component;

  begin

  G_NBit_REG_ReadData1: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_ReadData1(i),
			o_Q      => o_ReadData1(i));

  end generate G_NBit_REG_ReadData1;

  G_NBit_REG_ReadData2: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_ReadData2(i),
			o_Q      => o_ReadData2(i));

  end generate G_NBit_REG_ReadData2;

  G_NBit_REG_BrSigned: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_BrSigned(i),
			o_Q      => o_BrSigned(i));

  end generate G_NBit_REG_BrSigned;

  G_NBit_REG_Instr: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_instr(i),
			o_Q      => o_instrOut(i));

  end generate G_NBit_REG_Instr;

  G_NBit_REG_PCNext: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_PCNext(i),
			o_Q      => o_PCNext(i));

  end generate G_NBit_REG_PCNext;

  G_NBit_REG_RegDst: for i in 0 to 4 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_RegDst(i),
			o_Q      => o_RegDst(i));

  end generate G_NBit_REG_RegDst;

  G_NBit_REG_PCSrc: for i in 0 to 0 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_PCSrc,
			o_Q      => o_PCSrc);

  end generate G_NBit_REG_PCSrc;


  G_NBit_REG_CtrlWB: for i in 0 to 3 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlWB(i),
			o_Q      => o_CtrlWB(i));

  end generate G_NBit_REG_CtrlWB;

  G_NBit_REG_CtrlM: for i in 0 to 1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlM(i),
			o_Q      => o_CtrlM(i));

  end generate G_NBit_REG_CtrlM;

  G_NBit_REG_CtrlEX: for i in 0 to 7 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlEX(i),
			o_Q      => o_CtrlEX(i));

  end generate G_NBit_REG_CtrlEX;

  -- new
 -- G_NBit_REG_WriteReg: for i in 0 to 4 generate
 --     RegI: dffg port map(
 --         i_CLK => i_CLK,
   --       i_RST => i_RST,
    --      i_WE  => i_WE,
     --     i_D   => i_WriteReg(i),
       --   o_Q   => o_WriteReg(i)
     -- );
--  end generate G_NBit_REG_WriteReg;

  -- new
  
  --Reg_RegWrite: dffg port map(
    --  i_CLK => i_CLK,
      --i_RST => i_RST,
     -- i_WE  => i_WE,
    --  i_D   => i_RegWrite,
    --  o_Q   => o_RegWrite
 -- );

  end structural;