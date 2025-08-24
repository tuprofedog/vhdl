
	-- Declaración de las bibliotecas
	library ieee;
	use ieee.numeric_std.all;	  -- Permite el cast entre tipos de datos
	use ieee.std_logic_1164.all;    
	use ieee.std_logic_signed.all;  -- Permite operaciones con signo con datos tipo STD_LOGIC_VECTOR.
	
	---------------------------------------------------------------------------------------------------------------------
	--
	-- Declaración del paquete
	--
	---------------------------------------------------------------------------------------------------------------------
	package ALU is 
	
		signal aux : std_logic_vector(7 downto 0) := "00000000";
	
		--
		-- Declaracion de operaciones aritmeticas
		--
		procedure ADD(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure SUB(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure MUL(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure DIV(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
						  
		procedure INC(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure DEC(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		--
		-- Declaracion de operaciones logicas
		--
		procedure OPAND(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure OPOR(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure OPXOR(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure OPNOT(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure BCLR(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));
		
		procedure BSET(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0));		
								  
	end package;

	---------------------------------------------------------------------------------------------------------------------
	--
	-- Cuerpo o funciones del paquete
	--
	---------------------------------------------------------------------------------------------------------------------
	package body ALU is 
	
		---------------------------------------------------------------------------------------------------------------------
		--
		-- Operaciones aritmeticas
		--
		---------------------------------------------------------------------------------------------------------------------
	
		--
		-- Operacion suma aritmetica
		--
		procedure ADD(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando suma
				acumulador <= std_logic_vector(signed(acumulador) + signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
				
				-- comprobando si el resultado de la operacion fue un desborde
				if acumulador > "0000000011111111" then
					acumulador <= "0000000000000000";
					flag(1) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion resta aritmetica
		--
		procedure SUB(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- comprobando si el resultado fue negativo
				if acumulador < datos then
					flag(2) <= '1';
				end if;
				
				-- realizando resta
				acumulador <= std_logic_vector(signed(acumulador) - signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
				
				-- comprobando si el resultado de la operacion fue un desborde
				if acumulador > "0000000011111111" then
					acumulador <= "0000000000000000";
					flag(1) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion multiplicacion aritmetica
		--
		procedure MUL(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando multiplicacion
				acumulador <= std_logic_vector(signed(acumulador(7 downto 0)) * signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
				
				-- comprobando si el resultado de la operacion fue un desborde
				if acumulador > "0000000011111111" then
					acumulador <= "0000000000000000";
					flag(1) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion division aritmetica
		--
		procedure DIV(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando multiplicacion
				acumulador <= std_logic_vector(signed(acumulador) / signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion incremento aritmetica
		--
		procedure INC(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando incremento
				acumulador <= std_logic_vector(unsigned(acumulador) + 1);
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
				
				-- comprobando si el resultado de la operacion fue un desborde
				if acumulador > "0000000011111111" then
					acumulador <= "0000000000000000";
					flag(1) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion decremento aritmetica
		--
		procedure DEC(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- comprobando si el resultado fue negativo
				if acumulador = "0000000000000000" then
					flag(2) <= '1';
				end if;
				
				-- realizando decremento
				acumulador <= std_logic_vector(unsigned(acumulador) - 1);
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
				
				-- comprobando si el resultado de la operacion fue un desborde
				if acumulador > "0000000011111111" then
					acumulador <= "0000000000000000";
					flag(1) <= '1';
				end if;
		end procedure;
		
		---------------------------------------------------------------------------------------------------------------------
		--
		-- Operaciones logicas
		--
		---------------------------------------------------------------------------------------------------------------------
		
		--
		-- Operacion AND logica
		--
		procedure OPAND(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando operacion AND
				acumulador <= acumulador(15 downto 8) & std_logic_vector(signed(acumulador(7 downto 0)) AND signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion OR logica
		--
		procedure OPOR(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando operacion OR
				acumulador <= acumulador(15 downto 8) & std_logic_vector(signed(acumulador(7 downto 0)) OR signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion XOR logica
		--
		procedure OPXOR(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando operacion XOR
				acumulador <= acumulador(15 downto 8) & std_logic_vector(signed(acumulador(7 downto 0)) XOR signed(datos));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion NOT logica
		--
		procedure OPNOT(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando operacion NOT
				acumulador <= acumulador(15 downto 8) & std_logic_vector(NOT signed(acumulador(7 downto 0)));
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion BCLR logica
		--
		procedure BCLR(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando operacion BCLR
				acumulador(to_integer(unsigned(datos))) <= '0';
				
				-- comprobando si el resultado fue 0
				if acumulador = "0000000000000000" then
					flag(0) <= '1';
				end if;
		end procedure;
		
		--
		-- Operacion BSET logica
		--
		procedure BSET(signal acumulador: inout std_logic_vector(15 downto 0);
						  signal datos: in std_logic_vector(7 downto 0);
						  signal flag: out std_logic_vector(2 downto 0)) is
		begin
				-- reiniciando las banderas en caso de que estuvieran encendidas
				flag <= "000";
				
				-- realizando operacion BSET
				acumulador(to_integer(unsigned(datos))) <= '1';
				
				-- comprobando si el resultado de la operacion fue un desborde
				if acumulador > "0000000011111111" then
					acumulador <= "0000000000000000";
					flag(1) <= '1';
				end if;
		end procedure;
		
	end ALU;	