library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- Detecting Data Hazards (Taken from https://canvas.iastate.edu/files/27838455)
-- - Pass destination register numbers along pipeline
-- - e.g., ID/EX.RegisterRd = register number for Rd sitting in ID/EX pipeline register
-- - Possible Data Hazards when:
--   - ID/EX.RegisterRd = IF/ID.RegisterRs
--   - ID/EX.RegisterRd = IF/ID.RegisterRt
--   - EX/MEM.RegisterRd = IF/ID.RegisterRs
--   - EX/MEM.RegisterRd = IF/ID.RegisterRt
-- - When are these actually hazards?
--   - ID/Ex.RegWr
--   - EX/MEM.RegWr
--   - IF/ID instruction reads Rs or Rt (conservatively can stall just on a match...)
-- How to Stall the Pipeline (in HW)
-- - Force control values in ID/EX register to 0
--   - EX, MEM and WB do nop (no-operation)
-- - Prevent update of PC and IF/ID register
--   - Dependent instruction is decoded again
--   - Following instruction is fetched again

entity HazardDetectionUnit is
    port(
        -- Inputs
        IFIDRs       : in std_logic_vector(4 downto 0);
        IFIDRt       : in std_logic_vector(4 downto 0);
        IDEXRt       : in std_logic_vector(4 downto 0);
        IDEXMemRead  : in std_logic;
        -- Outputs
        PCWrite      : out std_logic;
        IFIDWrite    : out std_logic;
        Stall        : out std_logic
    );
end HazardDetectionUnit;

architecture Behavioral of HazardDetectionUnit is
begin
    process(IFIDRs, IFIDRt, IDEXRt, IDEXMemRead)
    begin
        -- Default values
        PCWrite   <= '1';
        IFIDWrite <= '1';
        Stall     <= '0';

        -- Hazard detection logic
        if ((IDEXMemRead = '1') and ((IDEXRt = IFIDRs) or (IDEXRt = IFIDRt))) then
            -- Hazard between ID/EX and IF/ID
            PCWrite   <= '0';
            IFIDWrite <= '0';
            Stall     <= '1';
        end if;
    end process;
end Behavioral;
