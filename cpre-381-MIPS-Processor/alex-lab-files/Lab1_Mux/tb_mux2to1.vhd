library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all; -- To handle std_logic I/O in simulation
use std.textio.all;            -- For basic I/O operations

-- Testbench entity for the multiplexer
entity tb_mux2to1 is
end tb_mux2to1;

-- Architecture of the testbench
architecture behavior of tb_mux2to1 is

  -- Component declaration for the unit under test (UUT)
  component mux2to1
    port(
      I0      : in  std_logic;
      I1      : in  std_logic;
      S       : in  std_logic;
      MUX_OUT : out std_logic
    );
  end component;

  -- Signals to connect to the UUT
  signal I0      : std_logic := '0';
  signal I1      : std_logic := '0';
  signal S       : std_logic := '0';
  signal MUX_OUT : std_logic;

begin

  -- Instantiate the Unit Under Test (UUT)
  DUT0: mux2to1
    port map(
      I0      => I0,
      I1      => I1,
      S       => S,
      MUX_OUT => MUX_OUT
    );

  -- Test process to apply various input combinations
  P_TEST_CASES: process
  begin
    -- Test case 1: S = 0, I0 = 0, I1 = 0 -> MUX_OUT should be 0
    I0 <= '0';
    I1 <= '0';
    S <= '0';
    wait for 20 ns;
    assert MUX_OUT = '0' report "Test case 1 failed: Expected MUX_OUT = 0" severity error;

    -- Test case 2: S = 0, I0 = 1, I1 = 0 -> MUX_OUT should be 1
    I0 <= '1';
    I1 <= '0';
    S <= '0';
    wait for 20 ns;
    assert MUX_OUT = '1' report "Test case 2 failed: Expected MUX_OUT = 1" severity error;

    -- Test case 3: S = 0, I0 = 0, I1 = 1 -> MUX_OUT should be 0
    I0 <= '0';
    I1 <= '1';
    S <= '0';
    wait for 20 ns;
    assert MUX_OUT = '0' report "Test case 3 failed: Expected MUX_OUT = 0" severity error;

    -- Test case 4: S = 1, I0 = 0, I1 = 0 -> MUX_OUT should be 0
    I0 <= '0';
    I1 <= '0';
    S <= '1';
    wait for 20 ns;
    assert MUX_OUT = '0' report "Test case 4 failed: Expected MUX_OUT = 0" severity error;

    -- Test case 5: S = 1, I0 = 1, I1 = 0 -> MUX_OUT should be 0
    I0 <= '1';
    I1 <= '0';
    S <= '1';
    wait for 20 ns;
    assert MUX_OUT = '0' report "Test case 5 failed: Expected MUX_OUT = 0" severity error;

    -- Test case 6: S = 1, I0 = 0, I1 = 1 -> MUX_OUT should be 1
    I0 <= '0';
    I1 <= '1';
    S <= '1';
    wait for 20 ns;
    assert MUX_OUT = '1' report "Test case 6 failed: Expected MUX_OUT = 1" severity error;

    -- Test case 7: S = 0, I0 = 1, I1 = 1 -> MUX_OUT should be 1
    I0 <= '1';
    I1 <= '1';
    S <= '0';
    wait for 20 ns;
    assert MUX_OUT = '1' report "Test case 7 failed: Expected MUX_OUT = 1" severity error;

    -- Test case 8: S = 1, I0 = 1, I1 = 1 -> MUX_OUT should be 1
    I0 <= '1';
    I1 <= '1';
    S <= '1';
    wait for 20 ns;
    assert MUX_OUT = '1' report "Test case 8 failed: Expected MUX_OUT = 1" severity error;

    -- End of simulation
    wait;
  end process;

end behavior;

