
	library ieee;
	use ieee.std_logic_1164.all;

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity ejemplo3 is

		-- entradas y salidas
		port( a,b,c: out std_logic_vector(2 downto 0);
			  selector: in std_logic_vector(1 downto 0);
			  x,y,z: in std_logic);

		-- asignacion manual de pines
		attribute pin_numbers of ejemplo3:
			entity is "selector(1):2 selector(0):3 x:5 y:6 z:7 a(2):14 a(1):15 a(0):16 " &
					  " b(2):17 b(1):18 b(0):19 c(2):20 c(1):21 c(0):22";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of ejemplo3 is
	begin

		-- Demultiplexor
		process(selector,x,y,z)
		begin
			
			if selector = "00" then
				a <= "000";
				b <= "000";
				c <= "000";
			elsif selector = "01" then
				a(2) <= x;
				a(1) <= y;
				a(0) <= z;
			elsif selector = "10" then
				b(2) <= x;
				b(1) <= y;
				b(0) <= z;
			else
				c(2) <= x;
				c(1) <= y;
				c(0) <= z;
			end if;
	
		end process;

	end architecture;
