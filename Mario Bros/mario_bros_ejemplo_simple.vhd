library ieee; 
use ieee.std_logic_1164.all; 
	
entity marrito is
	port ( jump: in std_logic;
		   clk, clr: in std_logic;
		   q: out std_logic_vector(6 downto 0));

	attribute pin_numbers of marrito:
		entity is "clk:1 jump:5 clr:3" & 
				   " q(0):23 q(1):22 q(2):21 q(3):20 q(4):19 q(5):18 q(6):17";
end marrito;

architecture codigo of marrito is
signal tope, suelta, noAutomatico: std_logic;
begin
	process(clr,clk,suelta)
	begin
		if clr = '1' then
			q <= "0000001";
			tope <= '0';
			suelta <= '0';
			noAutomatico <= '0';
		elsif rising_edge(clk) then

			if jump = '1' and q(0) = '1' then suelta <= '0';
			elsif jump = '0' and q(0) = '0' then suelta <= '1';
			end if;

			if noAutomatico = '1' then
				q(0) <= '1';
				if jump = '0' then
					noAutomatico <= '0'; 
				end if;
			elsif jump = '1' and tope = '0' and suelta <= '0' then
				q(0) <= q(6);
				q(1) <= q(0);
				q(2) <= q(1);
				q(3) <= q(2);
				q(4) <= q(3);
				q(5) <= q(4);
				q(6) <= q(5);
				if q(5) = '1' then
					tope <= '1';
				end if;
			elsif suelta = '1' and tope = '0' then
				q(0) <= q(1);
				q(1) <= q(2);
				q(2) <= q(3);
				q(3) <= q(4);
				q(4) <= q(5);
				q(5) <= q(6);
				q(6) <= q(0);
				if q(1) = '1' then
					suelta <= '0';
					noAutomatico <= '1';
				end if;
			elsif jump = '1' and tope = '1' then
				q(0) <= q(1);
				q(1) <= q(2);
				q(2) <= q(3);
				q(3) <= q(4);
				q(4) <= q(5);
				q(5) <= q(6);
				q(6) <= q(0);
				if q(1) = '1' then
					tope <= '0';
					suelta <= '0';
					noAutomatico <= '1';
				end if;
			elsif jump = '0' and tope = '1' then
				q(0) <= q(1);
				q(1) <= q(2);
				q(2) <= q(3);
				q(3) <= q(4);
				q(4) <= q(5);
				q(5) <= q(6);
				q(6) <= q(0);
				if q(1) = '1' then
					tope <= '0';
					suelta <= '0';
				end if;
			end if;
		end if;
	end process;
end codigo;











































