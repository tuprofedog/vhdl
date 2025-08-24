
	library ieee;
	use ieee.std_logic_1164.all;

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity cod is

		-- entradas y salidas
		port( entradas: in std_logic_vector(3 downto 0);
			  bcd: out std_logic_vector(6 downto 0);
			  salidas: out std_logic_vector(2 downto 0));

		-- asignacion manual de pines
		attribute pin_numbers of cod:
			entity is "entradas(3):2 entradas(2):3 entradas(1):4 entradas(0):5" &
					  " salidas(2):14 salidas(1):15 salidas(0):16 bcd(6):17" &
					  " bcd(5):18 bcd(4):19 bcd(3):20 bcd(2):21 bcd(1):22 bcd(0):23";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of cod is
	begin

		-- Multiplexor
		process(entradas)
		begin
			
			if entradas = "0001" then salidas <= "001";
			elsif entradas = "0010" then salidas <= "010";
			elsif entradas = "0100" then salidas <= "011";
			elsif entradas = "1000" then salidas <= "100";
			else salidas <= "000";
			end if;

		end process;

		-- Demultiplexor
		process(entradas)
		begin
			
			case entradas is
				when "0000" => bcd <= "000" & "0001"; -- 0
				when "0001" => bcd <= "1001111"; -- 1
				when "0010" => bcd <= "0010010"; -- 2
				when "0011" => bcd <= "0000110"; -- 3
				when "0100" => bcd <= "1001100"; -- 4
				when "0101" => bcd <= "0100100"; -- 5
				when others => bcd <= "1111111"; -- apagado
			end case;

		end process;

	end architecture;
