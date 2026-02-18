library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_mux32to1 is
end tb_mux32to1;

architecture behavior of tb_mux32to1 is

    -- Component Declaration for the Unit Under Test (UUT)
    component mux32to1
    Port (
        sel : in STD_LOGIC_VECTOR(4 downto 0);
        d : in STD_LOGIC_VECTOR(31 downto 0);
        y : out STD_LOGIC
    );
    end component;

    -- Testbench Signals
    signal sel : STD_LOGIC_VECTOR(4 downto 0) := "00000";
    signal d : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal y : STD_LOGIC;

begin
    -- Instantiate the Unit Under Test (UUT)
    uut: mux32to1 PORT MAP (
          sel => sel,
          d => d,
          y => y
        );

    -- Stimulus process to test the MUX functionality
    stim_proc: process
    begin
        -- Initialize inputs
        d <= "00000000000000000000000000000001"; -- Set input 0 high, rest low
        sel <= "00000";  -- Expect output y = '1'
        wait for 10 ns;

        d <= "00000000000000000000000000000100"; -- Set input 2 high, rest low
        sel <= "00010";  -- Expect output y = '1'
        wait for 10 ns;

        d <= "00000000000000000000000000010000"; -- Set input 4 high, rest low
        sel <= "00100";  -- Expect output y = '1'
        wait for 10 ns;

        d <= "10000000000000000000000000000000"; -- Set input 31 high, rest low
        sel <= "11111";  -- Expect output y = '1'
        wait for 10 ns;

        -- Additional test cases
        d <= "11111111111111111111111111111111"; -- Set all inputs high
        sel <= "10101";  -- Expect output y = '1'
        wait for 10 ns;

        -- End simulation
        wait;
    end process;

end behavior;

