library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;
library std;
use std.env.all;
use std.textio.all;

entity tb_OnesComp is
    generic(gCLK_HPER   : time := 10 ns);
end tb_OnesComp;

architecture structural of tb_OnesComp is

    constant cCLK_PER  : time := gCLK_HPER * 2;

    component OnesComp is
        generic(N  :  integer  := 32);
        Port (i_D0  :  in std_logic_vector  (N-1 downto 0);
              o_O  : out std_logic_vector (N-1 downto 0));
    end component;

    signal CLK, reset  :  std_logic := '0';
    signal d0 : std_logic_vector (32-1 downto 0);
    signal o  : std_logic_vector (32-1 downto 0);

begin

    DUT0 : OnesComp
        generic MAP(N => 32)
        port MAP(i_D0  =>  d0,
                 o_O  =>  o);

    P_TEST_CASES : process
    begin
        d0 <= "00000000000000000000000000000000";
        wait for cCLK_PER;
        assert o = "11111111111111111111111111111111"
          report "Test case 1 failed" severity error;

        d0 <= "11111111111111111111111111111111";
        wait for cCLK_PER;
        assert o = "00000000000000000000000000000000"
          report "Test case 2 failed" severity error;

        d0 <= "10101010101010101010101010101010";
        wait for cCLK_PER;
        assert o = "01010101010101010101010101010101"
          report "Test case 3 failed" severity error;

        d0 <= "01010101010101010101010101010101";
        wait for cCLK_PER;
        assert o = "10101010101010101010101010101010"
          report "Test case 4 failed" severity error;

        d0 <= "11111111111111110000000000000000";
        wait for cCLK_PER;
        assert o = "00000000000000001111111111111111"
          report "Test case 5 failed" severity error;

        d0 <= "11001100110011001100110011001100";
        wait for cCLK_PER;
        assert o = "00110011001100110011001100110011"
          report "Test case 6 failed" severity error;

        d0 <= "10000000000000000000000000000000";
        wait for cCLK_PER;
        assert o = "01111111111111111111111111111111"
          report "Test case 7 failed" severity error;

        d0 <= "00000000000000000000000000000001";
        wait for cCLK_PER;
        assert o = "11111111111111111111111111111110"
          report "Test case 8 failed" severity error;

        d0 <= "00000000000000001000000000000000";
        wait for cCLK_PER;
        assert o = "11111111111111110111111111111111"
          report "Test case 9 failed" severity error;

        d0 <= "11110000111100001111000011110000";
        wait for cCLK_PER;
        assert o = "00001111000011110000111100001111"
          report "Test case 10 failed" severity error;

        wait for cCLK_PER;
        assert o = "00001111000011110000111100001111"
          report "Test case 11 failed" severity error;

        d0 <= "00000000000000000000000000000001";
        wait for cCLK_PER;
        assert o = "11111111111111111111111111111110"
          report "Test case 12 failed" severity error;

        wait;
    end process;

end structural;

