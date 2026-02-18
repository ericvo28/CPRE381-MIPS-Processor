library IEEE;
use IEEE.std_logic_1164.all;

entity tb_mux2t1_N is
end tb_mux2t1_N;

architecture behavior of tb_mux2t1_N is

  -- Component declaration for the unit under test (UUT)
  component mux2t1_N
    generic(N : integer := 16);  -- Generic for N-bit width, default is 16
    port(
      i_S      : in std_logic;                  -- Select signal
      i_D0     : in std_logic_vector(N-1 downto 0); -- Input 0
      i_D1     : in std_logic_vector(N-1 downto 0); -- Input 1
      o_O      : out std_logic_vector(N-1 downto 0) -- Output
    );
  end component;

  -- Signals to connect to the UUT
  signal i_S      : std_logic := '0';                        -- Select signal
  signal i_D0     : std_logic_vector(15 downto 0) := (others => '0'); -- Input 0, 16-bit wide
  signal i_D1     : std_logic_vector(15 downto 0) := (others => '0'); -- Input 1, 16-bit wide
  signal o_O      : std_logic_vector(15 downto 0);           -- Output, 16-bit wide

begin

  -- Instantiate the Unit Under Test (UUT)
  DUT0: mux2t1_N
    generic map(
      N => 16  -- Test with 16-bit width
    )
    port map(
      i_S  => i_S,
      i_D0 => i_D0,
      i_D1 => i_D1,
      o_O  => o_O
    );

  -- Test process to apply various input combinations
  P_TEST_CASES: process
  begin
    -- Test case 1: i_S = 0, i_D0 = 0000000000000000, i_D1 = 1111111111111111
    -- Expected output o_O = i_D0 = 0000000000000000
    i_D0 <= "0000000000000000";
    i_D1 <= "1111111111111111";
    i_S  <= '0';
    wait for 20 ns;
    assert o_O = i_D0 report "Test case 1 failed: Expected o_O = i_D0" severity error;

    -- Test case 2: i_S = 1, i_D0 = 0000000000000000, i_D1 = 1111111111111111
    -- Expected output o_O = i_D1 = 1111111111111111
    i_S  <= '1';
    wait for 20 ns;
    assert o_O = i_D1 report "Test case 2 failed: Expected o_O = i_D1" severity error;

    -- Test case 3: i_S = 0, i_D0 = 1010101010101010, i_D1 = 0101010101010101
    -- Expected output o_O = i_D0 = 1010101010101010
    i_D0 <= "1010101010101010";
    i_D1 <= "0101010101010101";
    i_S  <= '0';
    wait for 20 ns;
    assert o_O = i_D0 report "Test case 3 failed: Expected o_O = i_D0" severity error;

    -- Test case 4: i_S = 1, i_D0 = 1010101010101010, i_D1 = 0101010101010101
    -- Expected output o_O = i_D1 = 0101010101010101
    i_S  <= '1';
    wait for 20 ns;
    assert o_O = i_D1 report "Test case 4 failed: Expected o_O = i_D1" severity error;

    -- Test case 5: i_S = 0, i_D0 = 1111000011110000, i_D1 = 0000111100001111
    -- Expected output o_O = i_D0 = 1111000011110000
    i_D0 <= "1111000011110000";
    i_D1 <= "0000111100001111";
    i_S  <= '0';
    wait for 20 ns;
    assert o_O = i_D0 report "Test case 5 failed: Expected o_O = i_D0" severity error;

    -- Test case 6: i_S = 1, i_D0 = 1111000011110000, i_D1 = 0000111100001111
    -- Expected output o_O = i_D1 = 0000111100001111
    i_S  <= '1';
    wait for 20 ns;
    assert o_O = i_D1 report "Test case 6 failed: Expected o_O = i_D1" severity error;

    -- End of simulation
    wait;
  end process;

end behavior;
