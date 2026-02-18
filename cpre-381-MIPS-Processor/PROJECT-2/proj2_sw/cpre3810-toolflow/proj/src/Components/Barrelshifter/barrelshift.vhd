
library IEEE;
use IEEE.std_logic_1164.all;

entity barrel_shifter is 
    port(i_clk  : in std_logic; -- Clock input
        i_I     : in std_logic_vector(31 downto 0); -- 32 bit input value
        i_S     : in std_logic_vector(4 downto 0); -- bit shift amount
        i_A     : in std_logic; -- 0 is logic, 1 is arithmetic
        i_D     : in std_logic; -- controls direction 0 is left, 1 is right
        o_O     : out std_logic_vector(31 downto 0)); -- 32 bit output
end entity;




architecture structural of barrel_shifter is

  component bitShift1 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
	);
   end component;

  component bitShift2 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
	);
   end component;

  component bitShift4 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
	);
   end component;

  component bitShift8 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
	);
   end component;

  component bitShift16 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
	);
   end component;




    signal out1    : std_logic_vector(31 downto 0); -- result of shift 1 bit
    signal out2    : std_logic_vector(31 downto 0); -- result of shift 2 bit
    signal out4    : std_logic_vector(31 downto 0); -- result of shift 4 bit
    signal out8    : std_logic_vector(31 downto 0); -- result of shift 8 bit


begin

    -- Instantiate the shift of a single bit--
    GbitShift1 : bitShift1
        port map(
            i_I => i_I,
            i_D => i_D,
            i_A => i_A,
            i_en => i_S(0),
            o_O => out1
        );

    -- Instantiate the shfit of 2 bits--
    GbitShift2 : bitShift2
        port map(
            i_I => out1,
            i_D => i_D,
            i_A => i_A,
            i_en => i_S(1),
            o_O => out2
        );

    -- Instantiate the shift of 4 bits--
    GbitShift4 : bitShift4
        port map(
            i_I => out2,
            i_D => i_D,
            i_A => i_A,
            i_en => i_S(2),
            o_O => out4
        );

    -- Instantiate the shift of 8 bits--
    GbitShift8 : bitShift8
        port map(
            i_I => out4,
            i_D => i_D,
            i_A => i_A,
            i_en => i_S(3),
            o_O => out8
        );

    -- Instantiate the shift of 16 bits--
    GbitShift16 : bitShift16
        port map(
            i_I => out8,
            i_D => i_D,
            i_A => i_A,
            i_en => i_S(4),
            o_O => o_O
        );
    



end structural;
