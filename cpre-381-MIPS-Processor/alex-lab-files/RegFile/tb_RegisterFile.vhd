-- Testbench for MIPS Register File
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RegisterFile_tb is
end RegisterFile_tb;

architecture Behavioral of RegisterFile_tb is

    -- Component Declaration
    component RegisterFile
        Port (
            i_Clk       : in  std_logic;
            i_Rst       : in  std_logic;
            i_ReadReg1  : in  std_logic_vector(4 downto 0);
            i_ReadReg2  : in  std_logic_vector(4 downto 0);
            i_WriteReg  : in  std_logic_vector(4 downto 0);
            i_WriteData : in  std_logic_vector(31 downto 0);
            i_RegWrite  : in  std_logic;
            o_ReadData1 : out std_logic_vector(31 downto 0);
            o_ReadData2 : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Signals
    signal i_Clk       : std_logic := '0';
    signal i_Rst       : std_logic;
    signal i_ReadReg1  : std_logic_vector(4 downto 0);
    signal i_ReadReg2  : std_logic_vector(4 downto 0);
    signal i_WriteReg  : std_logic_vector(4 downto 0);
    signal i_WriteData : std_logic_vector(31 downto 0);
    signal i_RegWrite  : std_logic;
    signal o_ReadData1 : std_logic_vector(31 downto 0);
    signal o_ReadData2 : std_logic_vector(31 downto 0);

    constant clk_period : time := 10 ns;

begin

    -- Instantiate the RegisterFile
    uut: RegisterFile
        Port map (
            i_Clk       => i_Clk,
            i_Rst       => i_Rst,
            i_ReadReg1  => i_ReadReg1,
            i_ReadReg2  => i_ReadReg2,
            i_WriteReg  => i_WriteReg,
            i_WriteData => i_WriteData,
            i_RegWrite  => i_RegWrite,
            o_ReadData1 => o_ReadData1,
            o_ReadData2 => o_ReadData2
        );

    -- Clock Generation
    clk_process : process
    begin
        while True loop
            i_Clk <= '0';
            wait for clk_period / 2;
            i_Clk <= '1';
            wait for clk_period / 2;
        end loop;
    end process;

    -- Stimulus Process
    stim_proc: process
    begin
        -- Reset
        i_Rst <= '1';
        i_RegWrite <= '0';
        i_ReadReg1 <= (others => '0');
        i_ReadReg2 <= (others => '0');
        i_WriteReg <= (others => '0');
        i_WriteData <= (others => '0');
        wait for 20 ns;
        i_Rst <= '0';

        -- Write 10 to Register $5
        i_WriteReg <= "00101";
        i_WriteData <= x"0000000A";
        i_RegWrite <= '1';
        wait for clk_period;
        i_RegWrite <= '0';

        -- Read from Register $5
        i_ReadReg1 <= "00101";
        wait for clk_period;

        -- Write 20 to Register $10
        i_WriteReg <= "01010";
        i_WriteData <= x"00000014";
        i_RegWrite <= '1';
        wait for clk_period;
        i_RegWrite <= '0';

        -- Read from Register $10
        i_ReadReg2 <= "01010";
        wait for clk_period;

        -- Attempt to Write to Register $0 (Should Have No Effect)
        i_WriteReg <= "00000";
        i_WriteData <= x"FFFFFFFF";
        i_RegWrite <= '1';
        wait for clk_period;
        i_RegWrite <= '0';

        -- Read from Register $0
        i_ReadReg1 <= "00000";
        wait for clk_period;

        -- End of Simulation
        wait;
    end process;

end Behavioral;


