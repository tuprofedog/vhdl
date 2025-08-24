
	-- libreria que contiene diversos paquetes
	library ieee;

	-- utilizar las funciones basicas
	use ieee.std_logic_1164.all;

	-- operaciones aritmeticas o para convertir datos
	-- use ieee.std_logic_arith.all;

	-- permite operaciones con o sin signo para std_logic_vector
	-- en caso de no requerirlas, por eso no se usan
	-- pero unsigned es lo mismo que std_logic_vector
	--
	-- use ieee.std_logic.unsigned.all;
	-- use ieee.std_logic.signed.all;
	-- aunque se puede usar mejor para ambos:
	-- use ieee.numeric_std.all;

	-- existen operaciones +,-,*,/ rol,ror,sll,srl,sla,sra
	-- pero entre otros tipos de datos integer,signed,unsigned

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity ejemplo1 is

		-- entradas y salidas
		port( clk,clr: in std_logic;
			  entradas: in std_logic_vector(3 downto 0);
			  salida1, salida2, salida3, salida4, salida5, salida6: out std_logic);

		-- asignacion manual de pines
		attribute pin_numbers of ejemplo1:
			entity is "clk:1 clr:2 entradas(3):4 entradas(2):5 entradas(1):6 entradas(0):7" &
					" salida1:17 salida2:18 salida3:19 salida4:20 salida5:21 salida6:22";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of ejemplo1 is

		-- declaraciones de señales
		signal aux1: integer := 0;
		constant aux2: std_logic := '0';

	begin

		-- salida fija
		salida1 <= '0';

		---------------------------------------------------------------------------
		-- Proceso principal
		---------------------------------------------------------------------------
		principal: process(entradas,salida2,salida3,salida4,salida5)
			variable aux3: std_logic_vector(1 downto 0) := "00";
		begin
			
			-- if/else
			-- =, /=, >, <, >=, <=, and, or, ...
			if entradas = "0000" then
				salida2 <= '1';
			elsif entradas = "0001" then
				salida2 <= '1';
			else
				salida2 <= '0';
			end if;

			-- case/when
			case entradas is
				when "0010" => salida3 <= '1';
				when "0011" => salida3 <= '1';
				when others => salida3 <= '0';
			end case;

		end process;

		-- when/else
			salida4 <= '1' when (entradas = "0100") else
					   '1' when (entradas = "0101") else
					   '0';
	
		-- with/select
		with entradas select
			salida5 <= '1' when "0110",
					   '1' when "0111",
					   '0' when others;

		---------------------------------------------------------------------------
		-- Proceso secundario
		---------------------------------------------------------------------------
		secundario: process(clk,clr,entradas,salida6)
		begin

			-- tomando en cuenta el reloj en alto
			-- es menos recomendada esta forma
			-- if clk'event and clk = '1' then
			
			-- otra forma de ver el reloj
			-- lo contrario es falling_edge(clk)
			if clr = '1' then
			
				salida6 <= '0';

			elsif rising_edge(clk) then
			
				if entradas = x"8" then
					salida6 <= '1';
				else
					salida6 <= '0';
				end if;
	
			end if;

		end process;

	end architecture;

