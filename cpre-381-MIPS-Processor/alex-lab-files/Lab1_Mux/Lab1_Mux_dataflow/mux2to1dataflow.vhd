library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mux_2to1 is
    Port (
        sel  : in  STD_LOGIC;    -- Select signal
        a    : in  STD_LOGIC;    -- Input 0
        b    : in  STD_LOGIC;    -- Input 1
        y    : out STD_LOGIC     -- Output
    );
end mux_2to1;

architecture Dataflow of mux_2to1 is
begin
    -- Conditional signal assignment statement
    y <= a when (sel = '0') else b;
end Dataflow;

