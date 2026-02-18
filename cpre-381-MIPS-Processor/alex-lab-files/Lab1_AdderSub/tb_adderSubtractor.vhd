library IEEE;
use IEEE.std_logic_1164.all;

-- Testbench for AdderSubtractor to validate functionality.
entity tb_AdderSubtractor is
generic(
  gCLK_HPER : time := 10 ns;
  A         : integer := 32
);
end tb_AdderSubtractor;

architecture structure of tb_AdderSubtractor is

  constant cCLK_PER : time := gCLK_HPER * 2;

  component AdderSubtractor is
    generic(N  : integer := 32);
    port(
      i_A  : in  std_logic_vector(N-1 downto 0);
      i_B  : in  std_logic_vector(N-1 downto 0);
      i_C  : in  std_logic;
      i_S  : in  std_logic;
      o_Sum : out std_logic_vector(N-1 downto 0);
      o_O   : out std_logic
    );
  end component;

  signal CLK  : std_logic := '0';
  signal i_toD0 : std_logic_vector(A-1 downto 0);
  signal i_toD1 : std_logic_vector(A-1 downto 0);
  signal i_toS  : std_logic;
  signal i_toD2 : std_logic;
  signal o_S  : std_logic_vector(A-1 downto 0);
  signal o_C  : std_logic;

begin

  GAdderSubtractor : AdderSubtractor
    generic MAP(N  => A)
    port MAP(
      i_A  => i_toD0,
      i_B  => i_toD1,
      i_C  => i_toD2,
      i_S  => i_toS,
      o_Sum => o_S,
      o_O   => o_C
    );

  -- Clock generation process
  P_CLK: process
  begin
    CLK <= '1';
    wait for gCLK_HPER;
    CLK <= '0';
    wait for gCLK_HPER;
  end process;

  -- Test process
  process
  begin
    -- Test 1: All zeros (basic operation)
    i_toD2 <= '0'; -- No carry-in
    i_toS  <= '0'; -- Addition mode
    i_toD0 <= (others => '0');
    i_toD1 <= (others => '0');
    wait for gCLK_HPER * 2;

    -- Test 2: Add with carry-in
    i_toD2 <= '1'; -- Carry-in
    i_toD0 <= (others => '0');
    i_toD1 <= (others => '0');
    wait for gCLK_HPER * 2;

    -- Test 3: Subtraction with borrow-in
    i_toS  <= '1'; -- Subtraction mode
    i_toD0 <= (others => '0');
    i_toD1 <= (others => '0');
    i_toD2 <= '1'; -- Borrow-in
    wait for gCLK_HPER * 2;

    -- Test 4: Maximum values (unsigned overflow check)
    i_toS  <= '0'; -- Addition mode
    i_toD0 <= (others => '1'); -- Maximum possible value
    i_toD1 <= (others => '1'); -- Maximum possible value
    wait for gCLK_HPER * 2;

    -- Test 5: Subtraction of maximum values (unsigned underflow check)
    i_toS  <= '1'; -- Subtraction mode
    i_toD0 <= (others => '1'); -- Maximum value
    i_toD1 <= (others => '1'); -- Maximum value
    i_toD2 <= '0'; -- No borrow-in
    wait for gCLK_HPER * 2;

    -- Test 6: Random small values, no carry/borrow
    i_toS  <= '0'; -- Addition mode
    i_toD0 <= "00000000000000000000000000001101"; -- 13
    i_toD1 <= "00000000000000000000000000000101"; -- 5
    i_toD2 <= '0'; -- No carry-in
    wait for gCLK_HPER * 2;

    -- Test 7: Subtraction of random small values
    i_toS  <= '1'; -- Subtraction mode
    i_toD0 <= "00000000000000000000000000001101"; -- 13
    i_toD1 <= "00000000000000000000000000000101"; -- 5
    i_toD2 <= '0'; -- No borrow-in
    wait for gCLK_HPER * 2;

    -- Test 8: Edge case - sign bit (testing overflow in two's complement)
    i_toS  <= '0'; -- Addition mode
    i_toD0 <= "10000000000000000000000000000000"; -- Minimum negative value (two's complement)
    i_toD1 <= "10000000000000000000000000000000"; -- Minimum negative value (two's complement)
    i_toD2 <= '0'; -- No carry-in
    wait for gCLK_HPER * 2;

    -- Test 9: Addition of mixed-sign values
    i_toS  <= '0'; -- Addition mode
    i_toD0 <= "10000000000000000000000000000001"; -- Large negative value (-2147483647)
    i_toD1 <= "01111111111111111111111111111111"; -- Large positive value (2147483647)
    i_toD2 <= '0'; -- No carry-in
    wait for gCLK_HPER * 2;

    -- Test 10: Subtraction with mixed-sign values
    i_toS  <= '1'; -- Subtraction mode
    i_toD0 <= "10000000000000000000000000000001"; -- Large negative value (-2147483647)
    i_toD1 <= "01111111111111111111111111111111"; -- Large positive value (2147483647)
    i_toD2 <= '0'; -- No borrow-in
    wait for gCLK_HPER * 2;

    -- End of test
    wait;
  end process;

end structure;

