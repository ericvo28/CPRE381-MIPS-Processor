library IEEE;
use IEEE.std_logic_1164.all;

entity ProgramCounter is

  port(i_CLK  : in std_logic;     -- Clock input
       i_RST        : in std_logic;
       PCin   : in std_logic_vector(31 downto 0); -- Updated value coming in
       PCout  : out std_logic_vector(31 downto 0));  -- Currently stored value

end ProgramCounter;

architecture mixed of ProgramCounter is


  component dffg is
  port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_D          : in std_logic;     -- Data value input
       o_Q          : out std_logic);   -- Data value output
  end component;


signal s_rst : std_logic;
signal s_pcin: std_logic_vector(31 downto 0);

begin

process(i_CLK, i_RST, PCin)
begin
if i_RST = '0' then

	s_rst <= i_RST;
	s_pcin <= PCin;
else
	s_rst <= '0';
	s_pcin <= x"00400000";

end if;

end process;

G_NBit_REG: for i in 0 to 31 generate
    RegI: dffg port map(i_CLK    => i_CLK,   
       			i_RST    => s_rst, 
          		i_WE     => '1',
             		i_D      => s_pcin(i),
			o_Q      => PCout(i));

  end generate G_NBit_REG;
  
end mixed;
