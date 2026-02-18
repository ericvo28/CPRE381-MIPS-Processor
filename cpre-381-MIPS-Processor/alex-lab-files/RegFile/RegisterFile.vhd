-- MIPS Register File Implementation
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RegisterFile is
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
end RegisterFile;

architecture Structural of RegisterFile is

    -- Component Declarations
    component decoder_5to32
        Port (
            D_IN  : in  std_logic_vector(4 downto 0);
            F_OUT : out std_logic_vector(31 downto 0)
        );
    end component;

    component N_bit_register
        generic (
            N : integer := 8
        );
        Port (
            i_CLK : in  std_logic;
            i_RST : in  std_logic;
            i_WE  : in  std_logic;
            i_D   : in  std_logic_vector(N-1 downto 0);
            o_Q   : out std_logic_vector(N-1 downto 0)
        );
    end component;

    -- Type Definitions and Signals
    type reg_array is array (31 downto 0) of std_logic_vector(31 downto 0);
    signal reg_outs          : reg_array;
    signal write_decode_out  : std_logic_vector(31 downto 0);
    signal write_enables     : std_logic_vector(31 downto 0);

begin

    -- Decoder for Write Register Selection
    decoder_inst : decoder_5to32
        Port map (
            D_IN  => i_WriteReg,
            F_OUT => write_decode_out
        );

    -- Write Enable Signals Generation
    write_enables <= write_decode_out and (31 downto 0 => i_RegWrite);

    -- Register $0 Initialization (Always Zero)
    reg_outs(0) <= (others => '0');

    -- Registers $1 to $31
    gen_regs : for i in 1 to 31 generate
        reg_inst : N_bit_register
            generic map (
                N => 32
            )
            Port map (
                i_CLK => i_Clk,
                i_RST => i_Rst,
                i_WE  => write_enables(i),
                i_D   => i_WriteData,
                o_Q   => reg_outs(i)
            );
    end generate gen_regs;

    -- Read Port 1 Multiplexer
    process(reg_outs, i_ReadReg1)
    begin
        o_ReadData1 <= reg_outs(to_integer(unsigned(i_ReadReg1)));
    end process;

    -- Read Port 2 Multiplexer
    process(reg_outs, i_ReadReg2)
    begin
        o_ReadData2 <= reg_outs(to_integer(unsigned(i_ReadReg2)));
    end process;

end Structural;


