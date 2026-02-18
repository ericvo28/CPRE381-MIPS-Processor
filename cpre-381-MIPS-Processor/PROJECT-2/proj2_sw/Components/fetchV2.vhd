library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity fetchV2 is 
    port(
        iCLK        : in std_logic;
        iRST        : in std_logic;
	zero	    : in std_logic;
	jump	    : in std_logic;
	branch 	    : in std_logic;
	instr       : in std_logic_vector(31 downto 0);
	o_pc        : out std_logic_vector(31 downto 0)
    );
end fetchV2;

architecture mixed of fetchV2 is


    component ProgramCounter is
        port (
            i_CLK        : in std_logic;
            i_RST        : in std_logic;
            PCin        : in std_logic_vector(31 downto 0);
            PCout       : out std_logic_vector(31 downto 0)
        );
    end component;

    component barrel_shifter is
        port(i_clk  : in std_logic; -- Clock input
        i_I     : in std_logic_vector(31 downto 0); -- 32 bit input value
        i_S     : in std_logic_vector(4 downto 0); -- bit shift amount
        i_A     : in std_logic; -- 0 is logic, 1 is arithmetic
        i_D     : in std_logic; -- controls direction 0 is left, 1 is right
        o_O     : out std_logic_vector(31 downto 0)); -- 32 bit output
    end component; 

    component mux2t1_N is
        generic(N : integer := 32);
        port(i_S          : in std_logic;		--select bit
       	     i_D0         : in std_logic_vector(31 downto 0);  --input 1
             i_D1         : in std_logic_vector(31 downto 0);  --input 2
             o_O          : out std_logic_vector(31 downto 0)  --output result
        );
    end component;

      component NbitAdder is
        Generic ( N : integer := 32 );  -- Configurable bit-width for the adder
 	port(i_Cin          : in std_logic;
             i_A            : in std_logic_vector(N-1 downto 0);
             i_B            : in std_logic_vector(N-1 downto 0);
             o_S            : out std_logic_vector(N-1 downto 0);
             o_Cout         : out std_logic);
    end component;

      component Extender is
  	port(i_S          : in std_logic_vector(15 downto 0);
    	     o_S          : out std_logic_vector(31 downto 0));
      end component;

      component andg2 is
 	 port(i_A          : in std_logic;
    	      i_B          : in std_logic;
              o_F          : out std_logic);
      end component;



    signal s_firAdderOut : std_logic_vector(31 downto 0);
    signal s_pcin  	: std_logic_vector(31 downto 0);
    signal s_pcout	: std_logic_vector(31 downto 0);
    signal s_shiftedOut : std_logic_vector(31 downto 0);
    signal s_shiftNo	: std_logic_vector(31 downto 0);
    signal s_branchAddr : std_logic_vector(15 downto 0);	
    signal s_extBranch	: std_logic_vector(31 downto 0);
    signal s_shiftedBranch : std_logic_vector(31 downto 0);
    signal s_secAdderOut : std_logic_vector(31 downto 0);
    signal s_andOut	: std_logic;
    signal s_mux1 	: std_logic_vector(31 downto 0);
    signal s_mux2	: std_logic_vector(31 downto 0);
    signal s_cout	: std_logic;

begin    

-- Maps the signal s_IMout to output instr
o_pc <= s_pcout;

PC1: ProgramCounter 
        port map(
            i_CLK => iCLK,
            i_RST => iRST,
            PCin => s_pcin,
            PCout => s_pcout
        );


Adder1: NbitAdder
        port map (
            i_Cin => '0',
            i_A => s_pcout,
            i_B => x"00000004",
            o_S => s_firAdderOut,
            o_Cout => s_cout
        );

Shifter1: barrel_shifter
        port map(
            i_clk => iCLK,
            i_I => instr,
            i_S => "00010",  -- Shift amount is 2
            i_A => '0',       -- Logical shift
            i_D => '0',       -- Shift left
            o_O =>  s_shiftNo
        );

s_shiftedOut(27 downto 0) <= s_shiftNo(27 downto 0);
s_shiftedOut(31 downto 28) <= s_firAdderOut(31 downto 28);

BranchExt : Extender
	port map(
		i_S => instr(15 downto 0),
		o_S => s_extBranch
	);

Shifter2: barrel_shifter
        port map(
            i_clk => iCLK,
            i_I => s_extBranch,
            i_S => "00010",  -- Shift amount is 2
            i_A => '0',       -- Logical shift
            i_D => '0',       -- Shift left
            o_O => s_shiftedBranch
        );

Adder2: NbitAdder
        port map (
            i_Cin => '0',	    
            i_A => s_firAdderOut,
            i_B => s_shiftedBranch,
            o_S => s_secAdderOut,
            o_Cout => s_cout
        );

And1 : andg2
 	 port map(i_A => zero,
    	      i_B => branch,
              o_F => s_andOut);

Mux1 : mux2t1_N
        port map(i_S  => s_andOut,
       	   	 i_D0 => s_firAdderOut,
                 i_D1 =>  s_secAdderOut,    
                 o_O  =>   s_mux1);

Mux2 : mux2t1_N  
        port map(i_S  => jump,
       	   	 i_D0 => s_mux1,
                 i_D1 =>  s_shiftedOut,    
                 o_O  =>  s_mux2);

Mux3 : mux2t1_N
        port map(i_S  => iRST,
       	   	 i_D0 => s_mux2,
                 i_D1 =>  x"00000000",    
                 o_O  =>  s_pcin);


end mixed;