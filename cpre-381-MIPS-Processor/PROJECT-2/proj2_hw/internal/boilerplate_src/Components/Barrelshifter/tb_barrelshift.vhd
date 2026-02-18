library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_barrel_shifter is
  generic(gCLK_HPER   : time := 50 ns);
end tb_barrel_shifter;

architecture behavior of tb_barrel_shifter is

    constant cCLK_PER  : time := gCLK_HPER / 2;

    component barrel_shifter is
        port(
            i_clk  : in std_logic;
            i_I    : in std_logic_vector(31 downto 0);
            i_S    : in std_logic_vector(4 downto 0);
            i_A    : in std_logic;
            i_D    : in std_logic;
            o_O    : out std_logic_vector(31 downto 0)
        );
    end component;

    signal s_clk  : std_logic := '0';
    signal s_I    : std_logic_vector(31 downto 0);
    signal s_S    : std_logic_vector(4 downto 0);
    signal s_A    : std_logic;
    signal s_D    : std_logic;
    signal s_O    : std_logic_vector(31 downto 0);


begin

    DUT: barrel_shifter
        port map (
            i_clk  => s_clk,
            i_I    => s_I,
            i_S    => s_S,
            i_A    => s_A,
            i_D    => s_D,
            o_O    => s_O
        );

 
  P_CLK: process
  begin
    s_CLK <= '0';
    wait for gCLK_HPER;
    s_CLK <= '1';
    wait for gCLK_HPER;
  end process;


    P_TB: process
    begin	
        s_I <= x"12345678"; 
        s_S <= "00001"; -- shift by 1
        s_A <= '0';
        s_D <= '0'; 
        wait for gCLK_HPER;
        
        s_I <= x"12345678";
        s_S <= "00010";	-- shift by 2
        s_A <= '0'; 
        s_D <= '1';
        wait for gCLK_HPER;
        
        s_I <= x"F2345678"; 
        s_S <= "00011"; -- shift by 3
        s_A <= '1'; 
        s_D <= '1'; 
        wait for gCLK_HPER;
        

        s_I <= x"F2345678";
        s_S <= "00100"; -- shift by 4
        s_A <= '1'; 
        s_D <= '0';
        wait for gCLK_HPER;

  
        wait;
    end process;

end architecture;