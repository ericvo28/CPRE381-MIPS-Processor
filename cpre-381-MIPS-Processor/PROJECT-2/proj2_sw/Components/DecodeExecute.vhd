library IEEE;
use IEEE.std_logic_1164.all;
use work.mypack.all;

entity DecodeExecute is
  generic(N : integer := 32);
  port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_Adder	    : in std_logic_vector(N-1 downto 0);
       i_ReadData1  : in std_logic_vector(N-1 downto 0); 
       i_ReadData2  : in std_logic_vector(N-1 downto 0);  
       i_BrSigned   : in std_logic_vector(N-1 downto 0);
       i_Instr2011  : in std_logic_vector(N-1 downto 0);
       i_CtrlWB     : in std_logic_vector(1 downto 0);
       i_CtrlM      : in std_logic_vector(2 downto 0);
       i_CtrlEX	    : in std_logic_vector(7 downto 0);
       o_Adder      : out std_logic_vector(N-1 downto 0);  
       o_ReadData1  : out std_logic_vector(N-1 downto 0);
       o_ReadData2  : out std_logic_vector(N-1 downto 0);
       o_BrSigned   : out std_logic_vector(N-1 downto 0);
       o_Instr2011  : out std_logic_vector(N-1 downto 0);
       o_CtrlWB     : out std_logic_vector(1 downto 0);
       o_CtrlM      : out std_logic_vector(2 downto 0);
       o_CtrlEX	    : out std_logic_vector(5 downto 0));
       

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

  G_NBit_REG_ADDER: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_Adder(i),
			o_Q      => o_Adder(i));

  end generate G_NBit_REG_ADDER;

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

  G_NBit_REG_Instr2011: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_Instr2011(i),
			o_Q      => o_Instr2011(i));

  end generate G_NBit_REG_Instr2011;

  G_NBit_REG_CtrlWB: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlWB(i),
			o_Q      => o_CtrlWB(i));

  end generate G_NBit_REG_CtrlWB;

  G_NBit_REG_CtrlM: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlM(i),
			o_Q      => o_CtrlM(i));

  end generate G_NBit_REG_CtrlM;

  G_NBit_REG_CtrlEX: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlEX(i),
			o_Q      => o_CtrlEX(i));

  end generate G_NBit_REG_CtrlEX;



  end structural;