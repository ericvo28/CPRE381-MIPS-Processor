library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_dmem is
end tb_dmem;

architecture behavior of tb_dmem is

    -- Component Declaration for the Unit Under Test (UUT)
    component mem
        generic 
        (
            DATA_WIDTH : natural := 32;
            ADDR_WIDTH : natural := 10
        );
        port
        (
            clk   : in std_logic;
            addr  : in std_logic_vector((ADDR_WIDTH-1) downto 0);
            data  : in std_logic_vector((DATA_WIDTH-1) downto 0);
            we    : in std_logic := '1';
            q     : out std_logic_vector((DATA_WIDTH -1) downto 0)
        );
    end component;

    -- Testbench signals
    signal clk_tb   : std_logic := '0';
    signal addr_tb  : std_logic_vector(9 downto 0); -- 10-bit address for 1024 locations
    signal data_tb  : std_logic_vector(31 downto 0); -- 32-bit data
    signal we_tb    : std_logic := '1';
    signal q_tb     : std_logic_vector(31 downto 0); -- 32-bit output

    -- Clock period (for simulation)
    constant clk_period : time := 10 ns;

    -- Test data array for the initial values to be read and re-written
    type data_array_t is array (0 to 9) of std_logic_vector(31 downto 0);
    signal test_data : data_array_t := (others => (others => '0'));

begin
    -- Clock generation
    clk_process : process
    begin
        clk_tb <= '0';
        wait for clk_period / 2;
        clk_tb <= '1';
        wait for clk_period / 2;
    end process;

    -- Instantiate the Unit Under Test (UUT)
    dmem: mem
        generic map (
            DATA_WIDTH => 32,
            ADDR_WIDTH => 10
        )
        port map (
            clk   => clk_tb,
            addr  => addr_tb,
            data  => data_tb,
            we    => we_tb,
            q     => q_tb
        );

    -- Testbench process
    stimulus : process
    begin
        -- Step 1: Read the first 10 values from memory (addresses 0 to 9)
        for i in 0 to 9 loop
            addr_tb <= std_logic_vector(to_unsigned(i, addr_tb'length)); -- Set address
            we_tb <= '0'; -- Disable write, read mode
            wait for clk_period; -- Wait for one clock cycle
            test_data(i) <= q_tb; -- Store read value
        end loop;

        -- Step 2: Write the same values to memory starting from address 0x100 (address 256)
        for i in 0 to 9 loop
            addr_tb <= std_logic_vector(to_unsigned(i + 256, addr_tb'length)); -- Address from 0x100
            data_tb <= test_data(i); -- Write the data read earlier
            we_tb <= '1'; -- Enable write mode
            wait for clk_period; -- Wait for one clock cycle
        end loop;

        -- Step 3: Verify the values written to memory starting from 0x100
        for i in 0 to 9 loop
            addr_tb <= std_logic_vector(to_unsigned(i + 256, addr_tb'length)); -- Address from 0x100
            we_tb <= '0'; -- Disable write, read mode
            wait for clk_period; -- Wait for one clock cycle
            assert (q_tb = test_data(i)) -- Check if read value matches written value
            report "Memory verification failed at address " & integer'image(i + 256)
            severity error;
        end loop;

        -- End of simulation
        wait;
    end process;

end behavior;


