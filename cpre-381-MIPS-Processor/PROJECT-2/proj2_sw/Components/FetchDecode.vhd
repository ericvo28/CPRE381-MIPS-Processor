library IEEE;
use IEEE.std_logic_1164.all;
use work.mypack.all;

entity FetchDecode is
  generic(N : integer := 32);
  port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_Adder	    : in std_logic_vector(N-1 downto 0);
       i_Instr      : in std_logic_vector(N-1 downto 0);     -- Data value input
       IF_Flush	    : in std_logic := '0';
       o_Adder      : out std_logic_vector(N-1 downto 0);   -- Data value output
       o_Instr      : out std_logic_vector(N-1 downto 0));

end FetchDecode;

architecture structural of FetchDecode is
  signal s_D     : std_logic;   
  signal s_Q     : std_logic;    
  signal s_Instr : std_logic_vector(N-1 downto 0);

  component dffg is
  port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_D          : in std_logic;     -- Data value input
       o_Q          : out std_logic);   -- Data value output
  end component;

  begin

  process(IF_Flush)
  begin
  	if IF_Flush = '0' then
		s_Instr <= i_Instr;
 	else 
      		s_Instr <= x"00000000";
  	end if;
  end process;

  G_NBit_REG_ADDER: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => i_Adder(i),
			o_Q      => o_Adder(i));

  end generate G_NBit_REG_ADDER;

  G_NBit_REG_INSTR: for i in 0 to N-1 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => i_RST, 
          		i_WE     => i_WE,
             		i_D      => s_Instr(i),
			o_Q      => o_Instr(i));

  end generate G_NBit_REG_INSTR;

  end structural;