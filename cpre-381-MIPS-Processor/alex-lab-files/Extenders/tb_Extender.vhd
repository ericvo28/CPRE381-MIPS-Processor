library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity tb_Extender is
end tb_Extender;

architecture Behavioral of tb_Extender is

    -- Signals for the inputs and outputs
    signal immediate_in : std_logic_vector(15 downto 0);
    signal ext_type : std_logic;
    signal extended_out : std_logic_vector(31 downto 0);

    -- Instantiate the extender unit
    component Extender
        Port (
            immediate_in : in std_logic_vector(15 downto 0);
            ext_type : in std_logic;
            extended_out : out std_logic_vector(31 downto 0)
        );
    end component;

begin
    uut: Extender port map (
        immediate_in => immediate_in,
        ext_type => ext_type,
        extended_out => extended_out
    );

    -- Test process
    process
    begin
        -- Test 1: Zero extension (ext_type = '0')
        immediate_in <= "0000000000001010"; -- 10 in decimal
        ext_type <= '0'; 
        wait for 10 ns;

        -- Test 2: Sign extension (ext_type = '1')
        immediate_in <= "1111111111111010"; -- -6 in decimal (2's complement)
        ext_type <= '1';
        wait for 10 ns;

        -- Test 3: Zero extension with different value
        immediate_in <= "0000111111110000"; -- 4080 in decimal
        ext_type <= '0';
        wait for 10 ns;

        -- Test 4: Sign extension with different value
        immediate_in <= "1000000000000001"; -- Large negative value
        ext_type <= '1';
        wait for 10 ns;

        wait;
    end process;

end Behavioral;


