library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all; -- To handle std_logic I/O in simulation
use std.textio.all;            -- For basic I/O operations

-- Testbench entity for the multiplexer
entity tb_mux_2to1 is
end tb_mux_2to1;

-- Architecture of the testbench
architecture behavior of tb_mux_2to1 is

  -- Component declaration for the unit under test (UUT)
  component mux_2to1
    port(
      a    : in  std_logic;    -- Input 0
      b    : in  std_logic;    -- Input 1
      sel  : in  std_logic;    -- Select signal
      y    : out std_logic     -- Output
    );
  end component;

  -- Signals to connect to the UUT
  signal a    : std_logic := '0';
  signal b    : std_logic := '0';
  signal sel  : std_logic := '0';
  signal y    : std_logic;

begin

  -- Instantiate the Unit Under Test (UUT)
  DUT0: mux_2to1
    port map(
      a   => a,
      b   => b,
      sel => sel,
      y   => y
    );

  -- Test process to apply various input combinations
  P_TEST_CASES: process
  begin
    -- Test case 1: sel = 0, a = 0, b = 0 -> y should be 0
    a <= '0';
    b <= '0';
    sel <= '0';
    wait for 20 ns;
    assert y = '0' report "Test case 1 failed: Expected y = 0" severity error;

    -- Test case 2: sel = 0, a = 1, b = 0 -> y should be 1
    a <= '1';
    b <= '0';
    sel <= '0';
    wait for 20 ns;
    assert y = '1' report "Test case 2 failed: Expected y = 1" severity error;

    -- Test case 3: sel = 0, a = 0, b = 1 -> y should be 0
    a <= '0';
    b <= '1';
    sel <= '0';
    wait for 20 ns;
    assert y = '0' report "Test case 3 failed: Expected y = 0" severity error;

    -- Test case 4: sel = 1, a = 0, b = 0 -> y should be 0
    a <= '0';
    b <= '0';
    sel <= '1';
    wait for 20 ns;
    assert y = '0' report "Test case 4 failed: Expected y = 0" severity error;

    -- Test case 5: sel = 1, a = 1, b = 0 -> y should be 0
    a <= '1';
    b <= '0';
    sel <= '1';
    wait for 20 ns;
    assert y = '0' report "Test case 5 failed: Expected y = 0" severity error;

    -- Test case 6: sel = 1, a = 0, b = 1 -> y should be 1
    a <= '0';
    b <= '1';
    sel <= '1';
    wait for 20 ns;
    assert y = '1' report "Test case 6 failed: Expected y = 1" severity error;

    -- Test case 7: sel = 0, a = 1, b = 1 -> y should be 1
    a <= '1';
    b <= '1';
    sel <= '0';
    wait for 20 ns;
    assert y = '1' report "Test case 7 failed: Expected y = 1" severity error;

    -- Test case 8: sel = 1, a = 1, b = 1 -> y should be 1
    a <= '1';
    b <= '1';
    sel <= '1';
    wait for 20 ns;
    assert y = '1' report "Test case 8 failed: Expected y = 1" severity error;

    -- End of simulation
    wait;
  end process;

end behavior;
