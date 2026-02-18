library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_barrel_shifter is
end entity;

architecture behavior of tb_barrel_shifter is

    -- Component Declaration for the Unit Under Test (UUT)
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

    -- Signals to connect to UUT
    signal i_clk  : std_logic := '0';
    signal i_I    : std_logic_vector(31 downto 0);
    signal i_S    : std_logic_vector(4 downto 0);
    signal i_A    : std_logic;
    signal i_D    : std_logic;
    signal o_O    : std_logic_vector(31 downto 0);

    -- Clock period definition
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: barrel_shifter
        port map (
            i_clk  => i_clk,
            i_I    => i_I,
            i_S    => i_S,
            i_A    => i_A,
            i_D    => i_D,
            o_O    => o_O
        );

    -- Clock process definitions
    clk_process : process
    begin
        i_clk <= '0';
        wait for clk_period / 2;
        i_clk <= '1';
        wait for clk_period / 2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin	
        i_I <= x"12345678"; -- input value
        i_S <= "00001"; -- shift by 1
        i_A <= '0'; -- logical shift
        i_D <= '0'; -- left shift
        wait for 20 ns;
        
        i_I <= x"12345678"; -- input value
        i_S <= "00010"; -- shift by 2
        i_A <= '0'; -- logical shift
        i_D <= '1'; -- right shift
        wait for 20 ns;
        
        i_I <= x"F2345678"; -- input value with sign extension
        i_S <= "00011"; -- shift by 3
        i_A <= '1'; -- arithmetic shift
        i_D <= '1'; -- right shift
        wait for 20 ns;
        

        i_I <= x"F2345678";
        i_S <= "00100"; -- shift by 4
        i_A <= '1'; -- arithmetic shift
        i_D <= '0'; -- left shift
        wait for 20 ns;

        -- End simulation
        wait;
    end process;

end architecture;