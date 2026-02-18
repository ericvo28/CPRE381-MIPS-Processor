library IEEE;
use IEEE.std_logic_1164.all;
use work.mypack.all;

entity MemoryWriteback is
  generic(N : integer := 32);
  port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_ALU	    : in std_logic_vector(N-1 downto 0);
       i_Mux1       : in std_logic_vector(N-1 downto 0); 
       i_Mux2       : in std_logic_vector(N-1 downto 0); 
       i_CtrlWB     : in std_logic_vector(1 downto 0);
       i_CtrlM      : in std_logic_vector(2 downto 0);
       o_ALU        : out std_logic_vector(N-1 downto 0);  
       o_Mux1       : out std_logic_vector(N-1 downto 0);
       o_Mux2       : out std_logic_vector(N-1 downto 0);
       o_CtrlWB     : out std_logic_vector(1 downto 0);
       o_CtrlM      : out std_logic_vector(2 downto 0));
       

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

  G_NBit_REG_ALU: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_ALU(i),
			o_Q      => o_ALU(i));

  end generate G_NBit_REG_ALU;

  G_NBit_REG_Mux1: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_Mux1(i),
			o_Q      => o_Mux1(i));

  end generate G_NBit_REG_Mux1;

  G_NBit_REG_Mux2: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_Mux2(i),
			o_Q      => o_Mux2(i));

  end generate G_NBit_REG_Mux2;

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


  end structural;