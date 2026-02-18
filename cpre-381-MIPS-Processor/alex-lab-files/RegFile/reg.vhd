library IEEE;
use IEE.std_logic_1164.all;

entity reg is

  port(rs        : in std_logic;     -- Reading port rs
       rt        : in std_logic;     -- Reading port rt
       rd        : in std_logic;     -- Writing port rd