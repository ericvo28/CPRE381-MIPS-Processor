library IEEE;
use IEEE.std_logic_1164.all;

entity MemoryWriteback is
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
       

end MemoryWriteback;

architecture structural of MemoryWriteback is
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

  G_NBit_REG_dmem: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_dmem(i),
			o_Q      => o_dmem(i));

  end generate G_NBit_REG_dmem;

  G_NBit_REG_ALUOut: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_ALUOut(i),
			o_Q      => o_ALUOut(i));

  end generate G_NBit_REG_ALUOut;

  G_NBit_REG_RegDst: for i in 0 to 4 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_RegDst(i),
			o_Q      => o_RegDst(i));

  end generate G_NBit_REG_RegDst;

  G_NBit_REG_Instr: for i in 0 to 31 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_instr(i),
			o_Q      => o_instr(i));

  end generate G_NBit_REG_Instr;


  G_NBit_REG_CtrlWB: for i in 0 to 3 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_CtrlWB(i),
			o_Q      => o_CtrlWB(i));

  end generate G_NBit_REG_CtrlWB;


  end structural; 
