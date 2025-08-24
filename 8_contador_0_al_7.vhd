----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    21:17:42 08/07/2021 
-- Design Name: 
-- Module Name:    contador - Codigo 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity contador is
    Port ( clk, clr : in  STD_LOGIC;
           t : in  STD_LOGIC;
           display : out  STD_LOGIC_VECTOR (6 downto 0);
           leds : out  STD_LOGIC_VECTOR (2 downto 0));
end contador;

architecture Codigo of contador is

	-- nuevo tipo de asignacion con valor de cero
	signal clkdiv: std_logic_vector(39 downto 0) := (others => '0');

	signal clk_out: std_logic;
	signal q: std_logic_vector(2 downto 0);

begin

	-- divisor de frecuencia del clk
	process(clk)
	begin
		if rising_edge(clk) then
			clkdiv <= clkdiv + 1;
		end if;
	end process;
	
	clk_out <= clkdiv(27);
	
	-- contador asincrono
	process(t,clk_out,clr,q)
	begin
	
		if clr = '1' then
			q <= "000";
		elsif rising_edge(clk_out) then
		
			-- primer ff
			if t = '1' then
				q(0) <= not q(0);
			else
				q(0) <= q(0);
			end if;
				
			-- segundo ff
			if q(0) = '1' then
				
				-- sustituyendo t1 por q0
				if q(0)  = '1' then
					q(1) <= not q(1);
				else
					q(1) <= q(1);
				end if;
				
				-- tercer ff
				if q(1) = '1' then
					
					-- sustituyendo t2 por q0 and q1
					if (q(0) and q(1)) = '1' then
						q(2) <= not q(2);
					else
						q(2) <= q(2);
					end if;
					
				end if;
				
			end if;
			
		end if;
	
	end process;

	-- visualizando en los leds
	leds <= q;
	
	-- salida al display catodo
	process(q)
	begin
	
		if 	q = "000" then display <= "0111111"; -- 0
		elsif q = "001" then display <= "0000110"; -- 1
		elsif q = "010" then display <= "1011011"; -- 2
		elsif q = "011" then display <= "1001111"; -- 3
		elsif q = "100" then display <= "1100110"; -- 4
		elsif q = "101" then display <= "1101101"; -- 5
		elsif q = "110" then display <= "1111101"; -- 6
		else 						display <= "0000111"; -- 7
		end if;
		
	end process;

end Codigo;

