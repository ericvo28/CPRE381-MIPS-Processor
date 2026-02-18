library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mux32to1 is
    Port (
        sel : in STD_LOGIC_VECTOR(4 downto 0);  -- 5-bit select input
        d : in STD_LOGIC_VECTOR(31 downto 0);   -- 32 data inputs
        y : out STD_LOGIC                       -- output
    );
end mux32to1;

architecture dataflow of mux32to1 is
begin
    -- Dataflow implementation using a with-select statement
    process (sel, d)
    begin
        case sel is
            when "00000" => y <= d(0);
            when "00001" => y <= d(1);
            when "00010" => y <= d(2);
            when "00011" => y <= d(3);
            when "00100" => y <= d(4);
            when "00101" => y <= d(5);
            when "00110" => y <= d(6);
            when "00111" => y <= d(7);
            when "01000" => y <= d(8);
            when "01001" => y <= d(9);
            when "01010" => y <= d(10);
            when "01011" => y <= d(11);
            when "01100" => y <= d(12);
            when "01101" => y <= d(13);
            when "01110" => y <= d(14);
            when "01111" => y <= d(15);
            when "10000" => y <= d(16);
            when "10001" => y <= d(17);
            when "10010" => y <= d(18);
            when "10011" => y <= d(19);
            when "10100" => y <= d(20);
            when "10101" => y <= d(21);
            when "10110" => y <= d(22);
            when "10111" => y <= d(23);
            when "11000" => y <= d(24);
            when "11001" => y <= d(25);
            when "11010" => y <= d(26);
            when "11011" => y <= d(27);
            when "11100" => y <= d(28);
            when "11101" => y <= d(29);
            when "11110" => y <= d(30);
            when "11111" => y <= d(31);
            when others => y <= '0'; -- Default case
        end case;
    end process;
end dataflow;

