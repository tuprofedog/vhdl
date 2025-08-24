library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity marrito is
    Port ( clk_in, clr, salto, avanzar, retroceder : in  STD_LOGIC;
           COL_ESCENARIO, COL_MARIO, COL_ENEMIGOS : out  STD_LOGIC_VECTOR (7 downto 0);
           FIL : out  STD_LOGIC_VECTOR (7 downto 0);
			  display: out STD_LOGIC_VECTOR (6 downto 0));
end marrito;
 
architecture Behavioral of marrito is
--señales de apoyo para operaciones con la matriz led
signal Xclk: STD_LOGIC;
signal Xfil, piso, enemigos, mariofilasvacias, ubicacionEnemigos, 
	ubicacionEnemigos2: STD_LOGIC_VECTOR (7 downto 0);
signal ubicacionDeMarioCol: STD_LOGIC_VECTOR (7 downto 0) := "01000000";
signal ubicacionDeMarioFil: STD_LOGIC_VECTOR (7 downto 0) := "11111101";
signal count: STD_LOGIC_VECTOR (2 downto 0) := "000";
signal conteo: STD_LOGIC_VECTOR (3 downto 0) := "0000";
signal clkdiv: STD_LOGIC_VECTOR(39 downto 0) := (others => '0');
signal fil1, fil2, fil3, fil4, fil5, fil6, fil7, fil8 : STD_LOGIC_VECTOR(135 downto 0);
signal marioMovimiento: STD_LOGIC_VECTOR(47 downto 0);

--señales de apoyo para cada caso validado
signal var1: INTEGER := 135;
signal varSalto, varSaltoBloques2, varSaltoBloques1: INTEGER := 55;
signal varMov: INTEGER := 47;
signal varInicio, esperarSalto, esperarSaltoBloques2, esperarSaltoBloques1: INTEGER := 7;
signal varGolpeo1, varCaida1: INTEGER := 31;
signal esperarGolpeo1, varCaida5: INTEGER := 5;
signal aplastado1, aplastado2, esperarGolpeo2, iniciarCaida3, esperarSaltoBloques3: INTEGER := 3;
signal varCaida2: INTEGER := 23;
signal noAutomatico,iniciarCaida1, arriba1, iniciarCaida2, arriba2, marioFail, arriba3, iniciarCaida5,
	ignorarMarioFail, enemigoInvisible1, enemigoInvisible2, enemigoInvisible3: INTEGER := 0;
	
begin
	--Escenario guardado en variables
    --como tal se debe ver los numeros (ceros y unos) como las columnas, 
    -- y las variable fil como el numero de fila que se esta dibujando
    fil1 <= "11111111" & "11111111" & "11111111" & "11111111" & "11111111" 
            & "11111110" & "01111111" & "11111111" & "00111110" & "00111111"
            & "11111111" & "11111111" & "11111111" & "11111101" & "11111111"
            & "11111111" & "11111111";
    
    fil2 <= "00000000" & "01111010" & "00100111" & "11110111" & "11011111" 
            & "11111110" & "00001111" & "01010000" & "00001110" & "00111000"
            & "01000010" & "00011111" & "10011001" & "00101000" & "10000100"
            & "00000000" & "00000000";

    fil3 <= "00000000" & "00010010" & "01110000" & "00100010" & "10000100" 
            & "00000000" & "00000010" & "01010000" & "00000110" & "00110000"
            & "11100010" & "00001111" & "00010001" & "11101001" & "11001110"
            & "00000000" & "00000000";

    fil4 <= "00000110" & "00011110" & "00000001" & "00111110" & "10000000" 
            & "00000000" & "00000011" & "11010010" & "00000010" & "00100000"
            & "00000111" & "00000111" & "00000000" & "01001000" & "00000000"
            & "00000000" & "00111100";

    fil5 <= "00000000" & "00000000" & "00000000" & "00000100" & "10000000" 
            & "10000000" & "00000000" & "10010000" & "11000000" & "00000000"
            & "00000000" & "00000000" & "00000000" & "01001000" & "00000000"
            & "00000000" & "00100100";

    fil6 <= "00000000" & "11000000" & "00000000" & "00000111" & "10000000" 
            & "00000000" & "00000000" & "11110000" & "00000000" & "00000000"
            & "00000000" & "00000000" & "00000000" & "01001001" & "11000000"
            & "00000000" & "00100100";

    fil7 <= "00000000" & "00000000" & "00000000" & "00000000" & "00000000" 
            & "00000000" & "00000000" & "00000000" & "00000000" & "00000000"
            & "00000000" & "00000000" & "00000000" & "01001000" & "10000000"
            & "00000000" & "00111100";
	 
    fil8 <= "00000000" & "00000000" & "00000000" & "00000000" & "00000000" 
            & "00000000" & "00000000" & "00000000" & "00000000" & "00000000"
            & "00000000" & "00000000" & "00000000" & "01111000" & "10000000"
            & "00000000" & "00000000";
				
   --definicion de los posibles movimientos que tendra mario
	marioMovimiento <= "01000000" & "00100000" & "00010000" & "00001000" & "00000100" & "00000010";
	mariofilasvacias <= "00000000";
	
	-- El clock
	process(clk_in)
	begin
		if rising_edge(clk_in) then
			clkdiv <= clkdiv + 1;
		end if;
	end process;
	
	Xclk <= clkdiv(27);
 
	--contador 0-15 donde se define que sucede cuando avanza, retrocede y para cuando muere
    process (avanzar,retroceder,count,var1,Xclk,ignorarMarioFail) 
    begin
        if Xclk ='1' and Xclk'event then
		      --para que no se reinicie infinitamente y porque no se 
				--puede modificar "marioFail" directamente
				if ignorarMarioFail = 1 and marioFail = 0 then
					ignorarMarioFail <= 0;
				end if;
				
				--para cuando mario muere o se presiona "clr"
				if ignorarMarioFail = 0 and (clr = '1' or marioFail = 1) then
					var1 <= 135;
					varMov <= 47; 
					ignorarMarioFail <= 1;
				--para cuando mario termina el nivel, se reinicia
				elsif var1 = 7 and count = "111" and ubicacionDeMarioCol = "00000010" then
					var1 <= 135;
					varMov <= 47;
				--para saber si mario esta intentando avanzar con un bloque enfrente
				--en tal caso, no se le permite
				elsif avanzar = '1' and
					(
					(ubicacionDeMarioFil = "11110111" and
					((var1 = 135 and ubicacionDeMarioCol = "00001000") or
					(var1 = 134 and ubicacionDeMarioCol = "00010000") or
					(var1 = 133 and ubicacionDeMarioCol = "00100000") or
					(var1 = 132 and ubicacionDeMarioCol = "01000000") or
					(var1 = 119 and ubicacionDeMarioCol = "00000010") or
					(var1 = 118 and ubicacionDeMarioCol = "00000100") or
					(var1 = 117 and ubicacionDeMarioCol = "00001000") or
					(var1 = 116 and ubicacionDeMarioCol = "00010000") or
					(var1 = 115 and ubicacionDeMarioCol = "00100000") or
					(var1 = 114 and ubicacionDeMarioCol = "01000000") or
					(var1 = 80 and ubicacionDeMarioCol = "00000010") or
					(var1 = 79 and ubicacionDeMarioCol = "00000100") or
					(var1 = 78 and ubicacionDeMarioCol = "00001000") or
					(var1 = 77 and ubicacionDeMarioCol = "00010000") or
					(var1 = 76 and ubicacionDeMarioCol = "00100000") or
					(var1 = 75 and ubicacionDeMarioCol = "01000000"))) 
					or
					(ubicacionDeMarioFil = "11111011" and
					((var1 = 105 and ubicacionDeMarioCol = "00000010") or
					(var1 = 104 and ubicacionDeMarioCol = "00000100") or
					(var1 = 103 and ubicacionDeMarioCol = "00001000") or
					(var1 = 102 and ubicacionDeMarioCol = "00010000") or
					(var1 = 101 and ubicacionDeMarioCol = "00100000") or
					(var1 = 100 and ubicacionDeMarioCol = "01000000")))
					or
					(ubicacionDeMarioFil = "11101111" and
					((var1 = 102 and ubicacionDeMarioCol = "00000010") or
					(var1 = 101 and ubicacionDeMarioCol = "00000100") or
					(var1 = 100 and ubicacionDeMarioCol = "00001000") or
					(var1 = 99 and ubicacionDeMarioCol = "00010000") or
					(var1 = 98 and ubicacionDeMarioCol = "00100000") or
					(var1 = 97 and ubicacionDeMarioCol = "01000000")))
					or
					(ubicacionDeMarioFil = "11011111" and
					((var1 = 134 and ubicacionDeMarioCol = "00000010") or
					(var1 = 133 and ubicacionDeMarioCol = "00000100") or
					(var1 = 132 and ubicacionDeMarioCol = "00001000") or
					(var1 = 131 and ubicacionDeMarioCol = "00010000") or
					(var1 = 130 and ubicacionDeMarioCol = "00100000") or
					(var1 = 129 and ubicacionDeMarioCol = "01000000")))
					) then
					
					count <=  count + 1;
				--para saber si mario esta intentando regresar con un bloque atras
				--en tal caso, no se le permite
				elsif retroceder = '1' and
					(
					(ubicacionDeMarioFil = "11110111" and
					((var1 = 134 and ubicacionDeMarioCol = "00000010") or
					(var1 = 133 and ubicacionDeMarioCol = "00000100") or
					(var1 = 132 and ubicacionDeMarioCol = "00001000") or
					(var1 = 131 and ubicacionDeMarioCol = "00010000") or
					(var1 = 130 and ubicacionDeMarioCol = "00100000") or
					(var1 = 129 and ubicacionDeMarioCol = "01000000") or
					(var1 = 107 and ubicacionDeMarioCol = "00000010") or
					(var1 = 106 and ubicacionDeMarioCol = "00000100") or
					(var1 = 105 and ubicacionDeMarioCol = "00001000") or
					(var1 = 104 and ubicacionDeMarioCol = "00010000") or
					(var1 = 103 and ubicacionDeMarioCol = "00100000") or
					(var1 = 102 and ubicacionDeMarioCol = "01000000") or
					(var1 = 78 and ubicacionDeMarioCol = "00000010") or
					(var1 = 77 and ubicacionDeMarioCol = "00000100") or
					(var1 = 76 and ubicacionDeMarioCol = "00001000") or
					(var1 = 75 and ubicacionDeMarioCol = "00010000") or
					(var1 = 74 and ubicacionDeMarioCol = "00100000") or
					(var1 = 73 and ubicacionDeMarioCol = "01000000"))) 
					or
					(ubicacionDeMarioFil = "11111011" and
					((var1 = 103 and ubicacionDeMarioCol = "00000010") or
					(var1 = 102 and ubicacionDeMarioCol = "00000100") or
					(var1 = 101 and ubicacionDeMarioCol = "00001000") or
					(var1 = 100 and ubicacionDeMarioCol = "00010000") or
					(var1 = 99 and ubicacionDeMarioCol = "00100000") or
					(var1 = 98 and ubicacionDeMarioCol = "01000000")))
					or
					(ubicacionDeMarioFil = "11101111" and
					((var1 = 100 and ubicacionDeMarioCol = "00000010") or
					(var1 = 99 and ubicacionDeMarioCol = "00000100") or
					(var1 = 98 and ubicacionDeMarioCol = "00001000") or
					(var1 = 97 and ubicacionDeMarioCol = "00010000") or
					(var1 = 96 and ubicacionDeMarioCol = "00100000") or
					(var1 = 95 and ubicacionDeMarioCol = "01000000")))
					) then
					
					count <=  count + 1;
				--para cuando mario se caiga en un hueco, se impedira que haga algo
				elsif (ubicacionDeMarioFil = "11111101" and 
					   ((var1 = 94 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 93 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 93 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 92 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 92 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 91 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 91 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 90 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 90 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 89 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 89 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 88 and ubicacionDeMarioCol = "01000000") 
						 or
						 (var1 = 77 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 72 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 72 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 71 and ubicacionDeMarioCol = "01000000")
						 or
						 (var1 = 77 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00100000") 
						 or
						 (var1 = 70 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 69 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 69 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 68 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 68 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 68 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 67 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 67 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 67 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 66 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 66 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 66 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 65 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 65 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 65 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 64 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 64 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 63 and ubicacionDeMarioCol = "01000010")
						 or
						 (var1 = 31 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 30 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 29 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 28 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 27 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 26 and ubicacionDeMarioCol = "01000000")))
						 or
					    iniciarCaida3 < 3 then
						 
					count <=  count + 1;
				--para cuando mario avanza y ya esta pegado a la parte derecha de la matriz
				--entonces avanzara la pantalla
				elsif avanzar = '1' and var1 /= 7 and count = "111" and ubicacionDeMarioCol = "00000010" then
					count <=  count + 1;
					var1 <= var1 - 1;
				--para cuando mario regresa y ya esta pegado a la parte izquierda de la matriz
				--entonces retrocedera la pantalla
				elsif retroceder = '1' and var1 /= 135 and count = "111" and ubicacionDeMarioCol = "01000000" then
					count <=  count + 1;
					var1 <= var1 + 1;
				--para cuando mario avanza y no esta pegado a la parte derecha de la matriz
				--entonces no avanzara la pantalla solo mario
				elsif avanzar = '1' and count = "111" and varMov /= 7 then
					count <=  count + 1;
					varMov <= varMov - 8;
				--para cuando mario retrocede y no esta pegado a la parte izquierda de la matriz
				--entonces no retrocedera la pantalla solo mario
				elsif retroceder = '1' and count = "111" and varMov /= 47 then
					count <=  count + 1;
					varMov <= varMov + 8;
				--en caso de no hacer nada, se debe seguir mostrando todo el escenario, enemigos y a mario
				else
					count <=  count + 1;
				end if;
        end if;
    end process;
	 
	 --contador de anillo para las filas de la matriz, 
	 --ya que esta debe alimentarse para que se vean las columnas
	 process(Xfil,count) 
	 begin
					case count is
						 when "000" => Xfil <= "01111111";
						 when "001" => Xfil <= "10111111";
						 when "010" => Xfil <= "11011111";
						 when "011" => Xfil <= "11101111";
						 when "100" => Xfil <= "11110111";
						 when "101" => Xfil <= "11111011";
						 when "110" => Xfil <= "11111101";
						 when "111" => Xfil <= "11111110";
						 when others => Xfil <= "00000000";
					end case;	
	 end process;

	 process(varInicio,esperarSalto,varSalto,mariofilasvacias,Xfil,Xclk,fil1,fil2,fil3,fil4,fil5,fil6,aplastado1,
				fil7,fil8,var1,salto,noAutomatico,varGolpeo1,varMov,ubicacionDeMarioCol,esperarGolpeo1, enemigos,
				varGolpeo1,ubicacionDeMarioFil,esperarGolpeo2,avanzar,retroceder,varCaida1,arriba1,iniciarCaida1,
				varCaida2,arriba2,iniciarCaida2,iniciarCaida3,piso,enemigoInvisible1,enemigoInvisible2,enemigoInvisible3,
				aplastado2,ubicacionEnemigos,ubicacionEnemigos2,conteo,varSaltoBloques1,esperarSaltoBloques1,esperarSaltoBloques2,
				arriba3,iniciarCaida5,varCaida5)
	 begin
			if Xclk'event and Xclk = '1' then
				--
				--
				--if's para el escenario y para la interaccion entre el escenario, enemigos y mario
				--
				--
				if (salto /= '1' or noAutomatico = 1) and esperarSalto = 7 and esperarGolpeo1 = 5 
					and esperarGolpeo2 = 3 and iniciarCaida1 = 0 and arriba1 = 0 and ubicacionDeMarioFil = "11111101"
					and iniciarCaida2 = 0 and arriba2 = 0 and iniciarCaida3 = 3 and iniciarCaida5 = 5
					and piso = "11111111" and aplastado1 = 3 and aplastado2 = 3 and esperarSaltoBloques1 = 7 
					and esperarSaltoBloques2 = 7 and iniciarCaida5 = 0 and arriba3 = 0 then
					case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);		
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= marioMovimiento(varMov);
								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 ubicacionDeMarioFil <= "11111101";
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
					  end case;
					  
					  if salto = '0' then
							noAutomatico <= 0;
						end if;
						
					  if marioFail = 1 then
							marioFail <= 0;
					  end if;
				  --
				  --
				  --caso donde mario aplasta a un enemigo a altura del piso
				  --
				  --
				  elsif 
						((ubicacionDeMarioFil = "11111011" and ubicacionDeMarioCol = ubicacionEnemigos and retroceder = '0' 
							and (enemigoInvisible1 = 0 or var1 < 127 or conteo = "0001") and 
							enemigoInvisible2 = 0 and avanzar = '0') and Xfil = "01111111") or aplastado1 < 3 then
							case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if aplastado1 > 0 then
									aplastado1 <= aplastado1 - 1;
								 else
									aplastado1 <= 3;
									conteo <= conteo + 1;
								 end if;
								 
								 --en caso que haya saltado o en caso que este cayendo
								 --de los bloques 1
								 if varCaida1 /= 31 then
									varCaida1 <= 31;
								 end if;
								 
								 if varSalto /= 55 then
									varSalto <= 55;
								 end if;
								 
								 if esperarSalto /= 7 then
									esperarSalto <= 7;
								 end if;
								 
								 if iniciarCaida1 /= 0 then
									iniciarCaida1 <= 0;
								 end if;
								 
								 if arriba1 /= 0 then
									arriba1 <= 0;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if aplastado1 = 2 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11110111";
								 else 
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if aplastado1 = 3 or aplastado1 = 1 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111011";
								 else 
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;	
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if aplastado1 = 0 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else 
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
					  end case;
				  --
				  --
				  --caso donde mario aplasta a un enemigo a altura 4
				  --
				  --
				  elsif 
						((ubicacionDeMarioFil = "11101111" and ubicacionDeMarioCol = ubicacionEnemigos2 and retroceder = '0' 
							and enemigoInvisible3 = 0 and avanzar = '0') and
								Xfil = "01111111") or aplastado2 < 3 then
							case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if aplastado2 > 0 then
									aplastado2 <= aplastado2 - 1;
								 else
									aplastado2 <= 3;
									conteo <= conteo + 1;
								 end if;
								 
								 --en caso que haya saltado o en caso que este cayendo
								 --de los bloques 1
								 if varSalto /= 55 then
									varSalto <= 55;
								 end if;
								 
								 if esperarSalto /= 7 then
									esperarSalto <= 7;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if aplastado2 = 2 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11110111";
								 else 
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if aplastado2 = 3 or aplastado2 = 1 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111011";
								 else 
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;	
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if aplastado2 = 0 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else 
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
					  end case;
				  --
				  --
				  --caso donde mario cae en un hoyo
				  --
				  --
				  elsif (ubicacionDeMarioFil = "11111101" and 
					   ((var1 = 94 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 93 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 93 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 92 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 92 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 91 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 91 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 90 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 90 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 89 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 89 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 88 and ubicacionDeMarioCol = "01000000") 
						 or
						 (var1 = 77 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 72 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 72 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 71 and ubicacionDeMarioCol = "01000000")
						 or
						 (var1 = 77 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 76 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 75 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 74 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 73 and ubicacionDeMarioCol = "00100000") 
						 or
						 (var1 = 70 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 69 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 69 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 68 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 68 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 68 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 67 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 67 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 67 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 66 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 66 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 66 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 65 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 65 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 65 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 64 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 64 and ubicacionDeMarioCol = "01000000") or
						 (var1 = 63 and ubicacionDeMarioCol = "01000010")
						 or
						 (var1 = 31 and ubicacionDeMarioCol = "00000010") or
						 (var1 = 30 and ubicacionDeMarioCol = "00000100") or
						 (var1 = 29 and ubicacionDeMarioCol = "00001000") or
						 (var1 = 28 and ubicacionDeMarioCol = "00010000") or
						 (var1 = 27 and ubicacionDeMarioCol = "00100000") or
						 (var1 = 26 and ubicacionDeMarioCol = "01000000")))
						 or
					    iniciarCaida3 < 3 then
					case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if iniciarCaida3 > 0 then
									iniciarCaida3 <= iniciarCaida3 - 1;
								 else
									iniciarCaida3 <= 3; 
									marioFail <= 1;
									ubicacionDeMarioFil <= "11111101";
									ubicacionDeMarioCol <= "01000000";
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if iniciarCaida3 = 2 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 if iniciarCaida3 = 1 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111110";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
--				  --
--				  --
--				  --caso donde mario cae de los bloques 4
--				  --
--				  --
--				  elsif iniciarCaida4 = 1 and Xfil = "01111111" then
--					case Xfil is   
--							when "01111111" => 
--								 COL_ESCENARIO(7) <=  fil8(var1); 
--								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								 if varCaida4 > 7 then
--									varCaida4 <= varCaida4 - 8;
--								 else
--									varCaida4 <= 23; 
--									iniciarCaida4 <= 0; 
--									arriba4 <= 0;  
--								 end if;
--							when "10111111" => 
--								 COL_ESCENARIO(7) <=  fil7(var1); 
--								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
--								 if varCaida4 = 23 then
--									 COL_MARIO(7)	<= marioMovimiento(varMov);
--									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
--									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
--									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
--									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
--									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
--									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
--									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
--									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
--									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
--									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
--									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
--									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
--									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
--									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
--									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
--									 ubicacionDeMarioFil <= "10111111";
--								 else
--									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								 end if;
--							when "11011111" => 
--								 COL_ESCENARIO(7) <=  fil6(var1); 
--								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
--								 if varCaida4 = 15 then
--									 COL_MARIO(7)	<= marioMovimiento(varMov);
--									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
--									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
--									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
--									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
--									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
--									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
--									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
--									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
--									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
--									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
--									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
--									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
--									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
--									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
--									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
--									 ubicacionDeMarioFil <= "11011111";
--								 else
--									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								 end if;
--							when "11101111" =>  
--								 COL_ESCENARIO(7) <=  fil5(var1); 
--								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil5(var1 - 7);
--								 if varCaida4 = 7 or varCaida4 = 0 then
--									 COL_MARIO(7)	<= marioMovimiento(varMov);
--									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
--									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
--									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
--									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
--									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
--									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
--									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
--									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
--									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
--									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
--									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
--									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
--									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
--									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
--									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
--									 ubicacionDeMarioFil <= "11101111";
--								 else
--									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								 end if;
--							when "11110111" => 
--								 COL_ESCENARIO(7) <=  fil4(var1); 
--								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11111011" => 
--								 COL_ESCENARIO(7) <=  fil3(var1); 
--								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11111101" =>
--								 COL_ESCENARIO(7) <=  fil2(var1); 
--								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11111110" =>
--								 COL_ESCENARIO(7) <=  fil1(var1); 
--								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								 piso(7) <=  fil1(var1); 
--								 piso(6) <=  fil1(var1 - 1); 
--								 piso(5) <=  fil1(var1 - 2); 
--								 piso(4) <=  fil1(var1 - 3); 
--								 piso(3) <=  fil1(var1 - 4); 
--								 piso(2) <=  fil1(var1 - 5); 
--								 piso(1) <=  fil1(var1 - 6); 
--								 piso(0) <=  fil1(var1 - 7); 
--							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
--						end case;
--						
--						if ubicacionDeMarioFil = "11101111" and 
--							(((var1 = 135 and ubicacionDeMarioCol /= "00000100" and ubicacionDeMarioCol /= "00000010")
--							or 
--							(var1 = 134 and ubicacionDeMarioCol /= "00001000" and ubicacionDeMarioCol /= "00000100") 
--							or 
--							(var1 = 133 and ubicacionDeMarioCol /= "00010000" and ubicacionDeMarioCol /= "00001000")
--							or
--							(var1 = 132 and ubicacionDeMarioCol /= "00100000" and ubicacionDeMarioCol /= "00010000")
--							or
--							(var1 = 131 and ubicacionDeMarioCol /= "01000000" and ubicacionDeMarioCol /= "00100000") 
--							or
--							(var1 = 130 and ubicacionDeMarioCol /= "01000000"))
--							or
--							((var1 = 118 and ubicacionDeMarioCol /= "00000010")
--							or 
--							(var1 = 117 and ubicacionDeMarioCol /= "00000100")
--							or 
--							(var1 = 116 and ubicacionDeMarioCol /= "00001000")
--							or
--							(var1 = 115 and ubicacionDeMarioCol /= "00010000")
--							or
--							(var1 = 114 and ubicacionDeMarioCol /= "00100000") 
--							or
--							(var1 = 113 and ubicacionDeMarioCol /= "01000000"))
--						   or
--							((var1 = 79 and ubicacionDeMarioCol /= "00000010") 
--							or
--							(var1 = 78 and ubicacionDeMarioCol /= "00000100") 
--							or
--							(var1 = 77 and ubicacionDeMarioCol /= "00001000") 
--							or
--							(var1 = 76 and ubicacionDeMarioCol /= "00010000") 
--							or
--							(var1 = 75 and ubicacionDeMarioCol /= "00100000") 
--							or
--							(var1 = 74 and ubicacionDeMarioCol /= "01000000"))) then		
--							
--							iniciarCaida1 <= 1;
--							arriba1 <= 0;
--					  end if;	
--				  --
--				  --
--				  --caso donde mario salta para subir a los bloques 4
--				  --
--				  --
--				  elsif 
--					(ubicacionDeMarioFil = "1011111" and Xfil = "01111111" and 
--					((var1 = 133 and ubicacionDeMarioCol = "00000010") or
--				   (var1 = 132 and ubicacionDeMarioCol = "00000100") or
--				   (var1 = 131 and ubicacionDeMarioCol = "00001000") or
--				   (var1 = 130 and ubicacionDeMarioCol = "00010000") or
--					(var1 = 129 and ubicacionDeMarioCol = "00100000") or
--					(var1 = 128 and ubicacionDeMarioCol = "01000000") 
--					or
--					(var1 = 132 and ubicacionDeMarioCol = "00000010") or
--				   (var1 = 131 and ubicacionDeMarioCol = "00000100") or
--				   (var1 = 130 and ubicacionDeMarioCol = "00001000") or
--				   (var1 = 129 and ubicacionDeMarioCol = "00010000") or
--					(var1 = 128 and ubicacionDeMarioCol = "00100000") or
--					(var1 = 127 and ubicacionDeMarioCol = "01000000")
--					or
--					(avanzar = '1' and
--					((var1 = 134 and ubicacionDeMarioCol = "00000010") or
--				   (var1 = 133 and ubicacionDeMarioCol = "00000100") or
--				   (var1 = 132 and ubicacionDeMarioCol = "00001000") or
--				   (var1 = 131 and ubicacionDeMarioCol = "00010000") or
--					(var1 = 130 and ubicacionDeMarioCol = "00100000") or
--					(var1 = 129 and ubicacionDeMarioCol = "01000000")
--					))
--					)) or arriba4 = 1 then
--						case Xfil is   
--							when "01111111" => 
--								 COL_ESCENARIO(7) <=  fil8(var1); 
--								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								  if esperarSaltoBloques1 /= 7 then
--										esperarSaltoBloques1 <= 7;
--								  end if;
--									
--								  if varSaltoBloques1 /= 55 then
--										varSaltoBloques1 <= 55;
--								  end if;
--								  
--								  if arriba1 = 1 then
--										arriba1 <= 0;
--								  end if;
--								  
--								  if arriba4 = 0 then
--										arriba4 <= 1;
--										if salto = '1' then
--											noAutomatico <= 1;
--									  end if;
--								  end if;
--								  
--								  if salto = '0' then
--										noAutomatico <= 0;
--								  end if;
--							when "10111111" => 
--								 COL_ESCENARIO(7) <=  fil7(var1); 
--								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
--								 COL_MARIO(7)	<= marioMovimiento(varMov);
--								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
--								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
--								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
--								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
--								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
--								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
--								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
--								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
--								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
--								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
--								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
--								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
--								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
--								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
--								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
--								 ubicacionDeMarioFil <= "10111111";
--							when "11011111" => 
--								 COL_ESCENARIO(7) <=  fil6(var1); 
--								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11101111" =>  
--								 COL_ESCENARIO(7) <=  fil5(var1); 
--								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11110111" => 
--								 COL_ESCENARIO(7) <=  fil4(var1); 
--								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11111011" => 
--								 COL_ESCENARIO(7) <=  fil3(var1); 
--								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);		
--							when "11111101" =>
--								 COL_ESCENARIO(7) <=  fil2(var1); 
--								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--							when "11111110" =>
--								 COL_ESCENARIO(7) <=  fil1(var1); 
--								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
--								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
--								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
--								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
--								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
--								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
--								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
--								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
--								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
--								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
--								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
--								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
--								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
--								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
--								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
--								 piso(7) <=  fil1(var1); 
--								 piso(6) <=  fil1(var1 - 1); 
--								 piso(5) <=  fil1(var1 - 2); 
--								 piso(4) <=  fil1(var1 - 3); 
--								 piso(3) <=  fil1(var1 - 4); 
--								 piso(2) <=  fil1(var1 - 5); 
--								 piso(1) <=  fil1(var1 - 6); 
--								 piso(0) <=  fil1(var1 - 7); 
--							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
--					  end case;
--					
--					  if (retroceder = '1' and 
--					     ((var1 = 134 and ubicacionDeMarioCol = "00000010") or
--						  (var1 = 133 and ubicacionDeMarioCol = "00000100") or
--						  (var1 = 132 and ubicacionDeMarioCol = "00001000") or
--						  (var1 = 131 and ubicacionDeMarioCol = "00010000") or
--						  (var1 = 130 and ubicacionDeMarioCol = "00100000") or
--						  (var1 = 129 and ubicacionDeMarioCol = "01000000"))) 
--						  or
--						  (avanzar = '1' and
--						  ((var1 = 131 and ubicacionDeMarioCol = "00000010") or
--						  (var1 = 130 and ubicacionDeMarioCol = "00000100") or
--						  (var1 = 129 and ubicacionDeMarioCol = "00001000") or
--						  (var1 = 128 and ubicacionDeMarioCol = "00010000") or
--						  (var1 = 127 and ubicacionDeMarioCol = "00100000") or
--						  (var1 = 126 and ubicacionDeMarioCol = "01000000"))) then
--							iniciarCaida4 <= 1;
--					  end if;
				  --
				  --
				  --caso donde mario salta estando en los bloques 1
				  --
				  --
				  elsif (salto = '1' and Xfil = "01111111" and arriba1 = 1 and noAutomatico = 0) or 
						esperarSaltoBloques1 < 7 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7) <= mariofilasvacias(varInicio);
								 COL_MARIO(6) <= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5) <= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4) <= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3) <= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2) <= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1) <= mariofilasvacias(varInicio - 6);
	                      COL_MARIO(0) <= mariofilasvacias(varInicio - 7);
								 
								 if varSaltoBloques1 > 7 then
										varSaltoBloques1 <= varSaltoBloques1 - 8;									
										esperarSaltoBloques1 <= esperarSaltoBloques1 - 1;
								 else
										varSaltoBloques1 <= 55;
										esperarSaltoBloques1 <= 7;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 if varSaltoBloques1 = 39 or varSaltoBloques1 = 31 or varSaltoBloques1 = 23 then
									 ubicacionDeMarioFil <= "10111111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 if varSaltoBloques1 = 47 or varSaltoBloques1 = 15 then
									 ubicacionDeMarioFil <= "11011111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 if varSaltoBloques1 = 55 or varSaltoBloques1 = 7 then
									 ubicacionDeMarioFil <= "11101111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
						
						if esperarSaltoBloques1 = 0 then
							esperarSaltoBloques1 <= 7;
							if salto = '1' then
								noAutomatico <= 1;
							end if;
						end if;
						
--						if ubicacionDeMarioFil = "1011111" and Xfil = "01111111" and 
--							((var1 = 133 and ubicacionDeMarioCol = "00000010") or
--							(var1 = 132 and ubicacionDeMarioCol = "00000100") or
--							(var1 = 131 and ubicacionDeMarioCol = "00001000") or
--							(var1 = 130 and ubicacionDeMarioCol = "00010000") or
--							(var1 = 129 and ubicacionDeMarioCol = "00100000") or
--							(var1 = 128 and ubicacionDeMarioCol = "01000000") 
--							or
--							(var1 = 132 and ubicacionDeMarioCol = "00000010") or
--							(var1 = 131 and ubicacionDeMarioCol = "00000100") or
--							(var1 = 130 and ubicacionDeMarioCol = "00001000") or
--							(var1 = 129 and ubicacionDeMarioCol = "00010000") or
--							(var1 = 128 and ubicacionDeMarioCol = "00100000") or
--							(var1 = 127 and ubicacionDeMarioCol = "01000000")
--							or
--							(avanzar = '1' and
--							((var1 = 134 and ubicacionDeMarioCol = "00000010") or
--							(var1 = 133 and ubicacionDeMarioCol = "00000100") or
--							(var1 = 132 and ubicacionDeMarioCol = "00001000") or
--							(var1 = 131 and ubicacionDeMarioCol = "00010000") or
--							(var1 = 130 and ubicacionDeMarioCol = "00100000") or
--							(var1 = 129 and ubicacionDeMarioCol = "01000000")
--							))) then
--							
--							arriba4 <= 1;
--						end if;
						
						if ubicacionDeMarioFil = "11101111" and 
							(((var1 = 135 and ubicacionDeMarioCol /= "00000100" and ubicacionDeMarioCol /= "00000010")
							or 
							(var1 = 134 and ubicacionDeMarioCol /= "00001000" and ubicacionDeMarioCol /= "00000100") 
							or 
							(var1 = 133 and ubicacionDeMarioCol /= "00010000" and ubicacionDeMarioCol /= "00001000")
							or
							(var1 = 132 and ubicacionDeMarioCol /= "00100000" and ubicacionDeMarioCol /= "00010000")
							or
							(var1 = 131 and ubicacionDeMarioCol /= "01000000" and ubicacionDeMarioCol /= "00100000") 
							or
							(var1 = 130 and ubicacionDeMarioCol /= "01000000"))
							or
							((var1 = 118 and ubicacionDeMarioCol /= "00000010")
							or 
							(var1 = 117 and ubicacionDeMarioCol /= "00000100")
							or 
							(var1 = 116 and ubicacionDeMarioCol /= "00001000")
							or
							(var1 = 115 and ubicacionDeMarioCol /= "00010000")
							or
							(var1 = 114 and ubicacionDeMarioCol /= "00100000") 
							or
							(var1 = 113 and ubicacionDeMarioCol /= "01000000"))
						   or
							((var1 = 79 and ubicacionDeMarioCol /= "00000010") 
							or
							(var1 = 78 and ubicacionDeMarioCol /= "00000100") 
							or
							(var1 = 77 and ubicacionDeMarioCol /= "00001000") 
							or
							(var1 = 76 and ubicacionDeMarioCol /= "00010000") 
							or
							(var1 = 75 and ubicacionDeMarioCol /= "00100000") 
							or
							(var1 = 74 and ubicacionDeMarioCol /= "01000000"))) then		
							
							iniciarCaida1 <= 1;
							arriba1 <= 0;
					  end if;	
				  --
				  --
				  --caso donde mario cae de los bloques 3
				  --
				  --
				  elsif iniciarCaida5 = 1 then
					case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if varCaida5 > 0 then
									varCaida5 <= varCaida5 - 1;
								 else
									varCaida5 <= 5;
									iniciarCaida5 <= 0;
									arriba3 <= 0;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 if varCaida5 = 5 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11011111";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 if varCaida5 = 4 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11101111";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if varCaida5 = 3 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11110111";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if varCaida5 = 2 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111011";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if varCaida5 = 1 or varCaida5 = 0 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
				  --
				  --
				  --caso donde mario salta estando en los bloques 3
				  --
				  --
				  elsif (salto = '1' and Xfil = "01111111" and arriba3 = 1 and noAutomatico = 0) or 
						esperarSaltoBloques3 < 3 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if esperarSaltoBloques3 > 0 then
									esperarSaltoBloques3 <= esperarSaltoBloques3 - 1;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 if esperarSaltoBloques3 = 2 or esperarSaltoBloques3 = 1 then
									 ubicacionDeMarioFil <= "10111111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 if esperarSaltoBloques3 = 3 or esperarSaltoBloques3 = 0 then
									 ubicacionDeMarioFil <= "11011111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
						
						if esperarSaltoBloques3 = 0 then
							esperarSaltoBloques3 <= 3;
							if salto = '1' then
								noAutomatico <= 1;
							end if;
						end if;
					  
					  if ubicacionDeMarioFil = "11011111" and 
							((var1 = 101 and ubicacionDeMarioCol /= "00000010") or
							(var1 = 100 and ubicacionDeMarioCol /= "00000100") or
							(var1 = 99 and ubicacionDeMarioCol /= "00001000") or
							(var1 = 98 and ubicacionDeMarioCol /= "00010000") or
							(var1 = 97 and ubicacionDeMarioCol /= "00100000") or
							(var1 = 96 and ubicacionDeMarioCol /= "01000000")) then
							
							iniciarCaida5 <= 1;
							arriba3 <= 0;
					  end if;
				  --
				  --
				  --caso donde mario salta para subir a los bloques 3
				  --
				  --
				  elsif 
					(ubicacionDeMarioFil = "11011111" and 
					((var1 = 101 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 100 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 99 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 98 and ubicacionDeMarioCol = "00010000") or
					(var1 = 97 and ubicacionDeMarioCol = "00100000") or
					(var1 = 96 and ubicacionDeMarioCol = "01000000") 
					or
					(avanzar = '1' and 
					((var1 = 102 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 101 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 100 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 99 and ubicacionDeMarioCol = "00010000") or
					(var1 = 98 and ubicacionDeMarioCol = "00100000") or
					(var1 = 97 and ubicacionDeMarioCol = "01000000")))
					) 
				   and Xfil = "01111111") or arriba3 = 1 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								  if esperarSaltoBloques2 /= 7 then
										esperarSaltoBloques2 <= 7;
								  end if;
									
								  if varSaltoBloques2 /= 55 then
										varSaltoBloques2 <= 55;
								  end if;
								  
								  if arriba3 = 0 then
										arriba3 <= 1;
										if salto = '1' then
											noAutomatico <= 1;
									  end if;
								  end if;
								  
								  if salto = '0' then
										noAutomatico <= 0;
								  end if;
								  
								  if arriba2 = 1 then
										arriba2 <= 0;
								  end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= marioMovimiento(varMov);
								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 ubicacionDeMarioFil <= "11011111";
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);		
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
					  end case;
					
					  if (retroceder = '1' and 
					     ((var1 = 102 and ubicacionDeMarioCol = "00000010") or
						   (var1 = 101 and ubicacionDeMarioCol = "00000100") or
							(var1 = 100 and ubicacionDeMarioCol = "00001000") or
							(var1 = 99 and ubicacionDeMarioCol = "00010000") or
							(var1 = 98 and ubicacionDeMarioCol = "00100000") or
							(var1 = 97 and ubicacionDeMarioCol = "01000000"))) 
						  or
						  (avanzar = '1' and
						  ((var1 = 100 and ubicacionDeMarioCol = "00000010") or
							(var1 = 99 and ubicacionDeMarioCol = "00000100") or
							(var1 = 98 and ubicacionDeMarioCol = "00001000") or
							(var1 = 97 and ubicacionDeMarioCol = "00010000") or
							(var1 = 96 and ubicacionDeMarioCol = "00100000") or
							(var1 = 95 and ubicacionDeMarioCol = "01000000"))) then
							iniciarCaida5 <= 1;
					  end if;
				  --
				  --
				  --caso donde mario salta estando en los bloques 2
				  --
				  --
				  elsif (salto = '1' and Xfil = "01111111" and arriba2 = 1 and noAutomatico = 0) or 
						esperarSaltoBloques2 < 7 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if varSaltoBloques2 > 7 then
									varSaltoBloques2 <= varSaltoBloques2 - 8;
									esperarSaltoBloques2 <= esperarSaltoBloques2 - 1;
								 else
									varSaltoBloques2 <= 55;
									esperarSaltoBloques2 <= esperarSaltoBloques2 - 1;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 if varSaltoBloques2 = 31 or varSaltoBloques2 = 23 then
									 ubicacionDeMarioFil <= "10111111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 if varSaltoBloques2 = 39 or varSaltoBloques2 = 15 then
									 ubicacionDeMarioFil <= "11011111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 if varSaltoBloques2 = 47 or varSaltoBloques2 = 7 then
									 ubicacionDeMarioFil <= "11101111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if varSaltoBloques2 = 55 then
									 ubicacionDeMarioFil <= "11110111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
						
						if esperarSaltoBloques2 = 0 then
							esperarSaltoBloques2 <= 7;
							if salto = '1' then
								noAutomatico <= 1;
							end if;
						end if;
					  
					  if ubicacionDeMarioFil = "11110111" and 
							((var1 = 104 and ubicacionDeMarioCol /= "00000010") or
							(var1 = 103 and ubicacionDeMarioCol /= "00000100") or
							(var1 = 102 and ubicacionDeMarioCol /= "00001000") or
							(var1 = 101 and ubicacionDeMarioCol /= "00010000") or
							(var1 = 100 and ubicacionDeMarioCol /= "00100000") or
							(var1 = 99 and ubicacionDeMarioCol /= "01000000")) then
							
							iniciarCaida1 <= 1;
							arriba2 <= 0;
					  end if;
				  --
				  --
				  --caso donde mario cae de los bloques 1
				  --
				  --
				  elsif iniciarCaida1 = 1 then
					case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if varCaida1 > 7 then
									varCaida1 <= varCaida1 - 8;
								 else
									varCaida1 <= 31; 
									iniciarCaida1 <= 0; 
									arriba1 <= 0;  
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 if varCaida1 = 31 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11101111";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if varCaida1 = 23 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11110111";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if varCaida1 = 15 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111011";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if varCaida1 = 7 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
				  --
				  --
				  --caso donde mario salta para subir a los bloques 1
				  --
				  --
				  elsif 
					(ubicacionDeMarioFil = "11101111" and 
					((avanzar = '1' and 
					((var1 = 135 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 134 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 133 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 132 and ubicacionDeMarioCol = "01000000") or
					
					(var1 = 119 and ubicacionDeMarioCol = "00000010") or
					(var1 = 118 and ubicacionDeMarioCol = "00000100") or
					(var1 = 117 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 116 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 115 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 114 and ubicacionDeMarioCol = "01000000") or
					
					(var1 = 80 and ubicacionDeMarioCol = "00000010") or
					(var1 = 79 and ubicacionDeMarioCol = "00000100") or
					(var1 = 78 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 77 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 76 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 75 and ubicacionDeMarioCol = "01000000"))) 
					or 
					(retroceder = '1' and
					((var1 = 134 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 133 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 132 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 131 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 130 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 129 and ubicacionDeMarioCol = "01000000") or
					
					(var1 = 117 and ubicacionDeMarioCol = "00000010") or
					(var1 = 116 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 115 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 114 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 113 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 112 and ubicacionDeMarioCol = "01000000") or
					
					(var1 = 78 and ubicacionDeMarioCol = "00000010") or
					(var1 = 77 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 76 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 75 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 74 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 73 and ubicacionDeMarioCol = "01000000")))
					or
					(var1 = 135 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 134 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 133 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 132 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 131 and ubicacionDeMarioCol = "01000000") 
					or
					(var1 = 135 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 134 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 133 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 132 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 131 and ubicacionDeMarioCol = "00100000") or
					(var1 = 130 and ubicacionDeMarioCol = "01000000") 
					or
					(var1 = 119 and ubicacionDeMarioCol = "00000010") or
					(var1 = 118 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 117 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 116 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 115 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 114 and ubicacionDeMarioCol = "01000000") 
					or
					(var1 = 79 and ubicacionDeMarioCol = "00000010") or
					(var1 = 78 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 77 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 76 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 75 and ubicacionDeMarioCol = "00100000") or
				   (var1 = 74 and ubicacionDeMarioCol = "01000000")
					) and Xfil = "01111111") or arriba1 = 1 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								  if esperarSalto /= 7 then
										esperarSalto <= 7;
								  end if;
									
								  if varSalto /= 55 then
										varSalto <= 55;
								  end if;
								  
								  if arriba1 = 0 then
										arriba1 <= 1;
										if salto = '1' then
											noAutomatico <= 1;
									  end if;
								  end if;
								  
								  if salto = '0' then
										noAutomatico <= 0;
								  end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= marioMovimiento(varMov);
								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 ubicacionDeMarioFil <= "11101111";
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);		
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
					  end case;
					
					  if (retroceder = '1' and 
					     ((var1 = 135 and ubicacionDeMarioCol = "00001000") or
						  (var1 = 134 and ubicacionDeMarioCol = "00010000") or
						  (var1 = 133 and ubicacionDeMarioCol = "00100000") or
						  (var1 = 132 and ubicacionDeMarioCol = "01000000") or
						  
						  (var1 = 119 and ubicacionDeMarioCol = "00000010") or
						  (var1 = 118 and ubicacionDeMarioCol = "00000100") or
						  (var1 = 117 and ubicacionDeMarioCol = "00001000") or
						  (var1 = 116 and ubicacionDeMarioCol = "00010000") or
						  (var1 = 115 and ubicacionDeMarioCol = "00100000") or
						  (var1 = 114 and ubicacionDeMarioCol = "01000000") or
							
						  (var1 = 80 and ubicacionDeMarioCol = "00000010") or
						  (var1 = 79 and ubicacionDeMarioCol = "00000100") or
						  (var1 = 78 and ubicacionDeMarioCol = "00001000") or
					     (var1 = 77 and ubicacionDeMarioCol = "00010000") or
						  (var1 = 76 and ubicacionDeMarioCol = "00100000") or
						  (var1 = 75 and ubicacionDeMarioCol = "01000000"))) 
						  or
						  (avanzar = '1' and
						  ((var1 = 134 and ubicacionDeMarioCol = "00000010") or
						  (var1 = 133 and ubicacionDeMarioCol = "00000100") or
						  (var1 = 132 and ubicacionDeMarioCol = "00001000") or
						  (var1 = 131 and ubicacionDeMarioCol = "00010000") or
						  (var1 = 130 and ubicacionDeMarioCol = "00100000") or
						  (var1 = 129 and ubicacionDeMarioCol = "01000000") or
						  
						  (var1 = 117 and ubicacionDeMarioCol = "00000010") or
						  (var1 = 116 and ubicacionDeMarioCol = "00000100") or
						  (var1 = 115 and ubicacionDeMarioCol = "00001000") or
						  (var1 = 114 and ubicacionDeMarioCol = "00010000") or
						  (var1 = 113 and ubicacionDeMarioCol = "00100000") or
						  (var1 = 112 and ubicacionDeMarioCol = "01000000") or
						
						  (var1 = 78 and ubicacionDeMarioCol = "00000010") or
						  (var1 = 77 and ubicacionDeMarioCol = "00000100") or
						  (var1 = 76 and ubicacionDeMarioCol = "00001000") or
						  (var1 = 75 and ubicacionDeMarioCol = "00010000") or
						  (var1 = 74 and ubicacionDeMarioCol = "00100000") or
						  (var1 = 73 and ubicacionDeMarioCol = "01000000"))) then
							iniciarCaida1 <= 1;
					  end if;
				  --
				  --
				  --caso donde mario cae de los bloques 2
				  --
				  --
				  elsif iniciarCaida2 = 1 then
					case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if varCaida2 > 7 then
									varCaida2 <= varCaida2 - 8;
								 else
									varCaida2 <= 23;
									iniciarCaida2 <= 0;
									arriba2 <= 0;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if varCaida2 = 23 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11110111";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if varCaida2 = 15 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111011";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if varCaida2 = 7 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
				  --
				  --
				  --caso donde mario salta para subir a los bloques 2
				  --
				  --
				  elsif 
					(ubicacionDeMarioFil = "11110111" and esperarSalto < 4 and 
					((var1 = 104 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 103 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 102 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 101 and ubicacionDeMarioCol = "00010000") or
					(var1 = 100 and ubicacionDeMarioCol = "00100000") or
					(var1 = 99 and ubicacionDeMarioCol = "01000000") 
					or
					(avanzar = '1' and 
					((var1 = 105 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 104 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 103 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 102 and ubicacionDeMarioCol = "00010000") or
					(var1 = 101 and ubicacionDeMarioCol = "00100000") or
					(var1 = 100 and ubicacionDeMarioCol = "01000000")))
					or
					(retroceder = '1' and 
					((var1 = 103 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 102 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 101 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 100 and ubicacionDeMarioCol = "00010000") or
					(var1 = 99 and ubicacionDeMarioCol = "00100000") or
					(var1 = 98 and ubicacionDeMarioCol = "01000000")))
					) 
				   and Xfil = "01111111") or arriba2 = 1 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								  if esperarSalto /= 7 then
										esperarSalto <= 7;
								  end if;
									
								  if varSalto /= 55 then
										varSalto <= 55;
								  end if;
								  
								  if arriba2 = 0 then
										arriba2 <= 1;
										if salto = '1' then
											noAutomatico <= 1;
									  end if;
								  end if;
								  
								  if salto = '0' then
										noAutomatico <= 0;
								  end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= marioMovimiento(varMov);
								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 ubicacionDeMarioFil <= "11110111";
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);		
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
					  end case;
					
					  if (retroceder = '1' and 
					     ((var1 = 105 and ubicacionDeMarioCol = "00000010") or
						   (var1 = 104 and ubicacionDeMarioCol = "00000100") or
							(var1 = 103 and ubicacionDeMarioCol = "00001000") or
							(var1 = 102 and ubicacionDeMarioCol = "00010000") or
							(var1 = 101 and ubicacionDeMarioCol = "00100000") or
							(var1 = 100 and ubicacionDeMarioCol = "01000000"))) 
						  or
						  (avanzar = '1' and
						  ((var1 = 103 and ubicacionDeMarioCol = "00000010") or
							(var1 = 102 and ubicacionDeMarioCol = "00000100") or
							(var1 = 101 and ubicacionDeMarioCol = "00001000") or
							(var1 = 100 and ubicacionDeMarioCol = "00010000") or
							(var1 = 99 and ubicacionDeMarioCol = "00100000") or
							(var1 = 98 and ubicacionDeMarioCol = "01000000"))) then
							iniciarCaida2 <= 1;
					  end if;
				  --
				  --
				  --caso donde mario golpea los bloques 1
				  --
				  --
				  elsif (salto = '1' and ubicacionDeMarioFil = "11111101" and Xfil = "01111111" and
				  ((var1 = 135 and (ubicacionDeMarioCol = "00000100" or ubicacionDeMarioCol = "00000010")) or
				   (var1 = 134 and (ubicacionDeMarioCol = "00001000" or ubicacionDeMarioCol = "00000100")) or
				   (var1 = 133 and (ubicacionDeMarioCol = "00010000" or ubicacionDeMarioCol = "00001000")) or
				   (var1 = 132 and (ubicacionDeMarioCol = "00100000" or ubicacionDeMarioCol = "00010000")) or
				   (var1 = 131 and (ubicacionDeMarioCol = "01000000" or ubicacionDeMarioCol = "00100000")) or
					(var1 = 130 and ubicacionDeMarioCol = "01000000") or
					
					(var1 = 118 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 117 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 116 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 115 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 114 and ubicacionDeMarioCol = "00100000") or
					(var1 = 113 and ubicacionDeMarioCol = "01000000") or
	
					(var1 = 79 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 78 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 77 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 76 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 75 and ubicacionDeMarioCol = "00100000") or
					(var1 = 74 and ubicacionDeMarioCol = "01000000"))) or esperarGolpeo2 < 2 then
						case Xfil is    
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								
								if esperarGolpeo2 > 0 then
									esperarGolpeo2 <= esperarGolpeo2 - 1;
								 else
									if salto = '1' then
										noAutomatico <= 1;
									end if;
									esperarGolpeo2 <= 3;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if esperarGolpeo2 = 2 or esperarGolpeo2 = 1 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111011";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);	
								end if;
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if esperarGolpeo2 = 0 or esperarGolpeo2 = 3 then
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
									 ubicacionDeMarioFil <= "11111101";
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);	
								end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
				  --
				  --
				  --caso donde mario golpea los bloques 2
				  --
				  --var1-1 y var1-2
				  elsif salto = '1' and ubicacionDeMarioFil = "11111101" and Xfil = "01111111" and
				  ((var1 = 104 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 103 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 102 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 101 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 100 and ubicacionDeMarioCol = "00100000") or
					(var1 = 99 and ubicacionDeMarioCol = "01000000")) then
						case Xfil is    
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);	
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= marioMovimiento(varMov);
								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 ubicacionDeMarioFil <= "11111101";
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
				  --
				  --
				  --caso donde mario golpea los bloques 3
				  --
				  --
				  elsif (salto = '1' and Xfil = "01111111" and ubicacionDeMarioFil = "11111101" and 
				  ((var1 = 101 and ubicacionDeMarioCol = "00000010") or
				   (var1 = 100 and ubicacionDeMarioCol = "00000100") or
				   (var1 = 99 and ubicacionDeMarioCol = "00001000") or
				   (var1 = 98 and ubicacionDeMarioCol = "00010000") or
				   (var1 = 97 and ubicacionDeMarioCol = "00100000") or
					(var1 = 96 and ubicacionDeMarioCol = "01000000"))) or esperarGolpeo1 < 5 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if varGolpeo1 > 7 then
									varGolpeo1 <= varGolpeo1 - 8;
									esperarGolpeo1 <= esperarGolpeo1 - 1;
								 else
									varGolpeo1 <= 31;
									esperarGolpeo1 <= esperarGolpeo1 - 1;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if varGolpeo1 = 15 then
								    ubicacionDeMarioFil <= "11110111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								    ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if varGolpeo1 = 23 or varGolpeo1 = 7 then
								    ubicacionDeMarioFil <= "11111011";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if varGolpeo1 = 31 then
								    ubicacionDeMarioFil <= "11111101";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
						
						if esperarGolpeo1 = 0 then
							esperarGolpeo1 <= 5;
							if salto = '1' then
								noAutomatico <= 1;
							end if;
						end if;		
				  --
				  --
				  --caso donde mario salta estando en el piso sin tener bloques arriba
				  --
				  --
				  elsif (salto = '1' and Xfil = "01111111" and ubicacionDeMarioFil = "11111101" and noAutomatico = 0) or 
						esperarSalto < 7 then
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 if varSalto > 7 then
									varSalto <= varSalto - 8;
									esperarSalto <= esperarSalto - 1;
								 else
									varSalto <= 55;
									esperarSalto <= esperarSalto - 1;
								 end if;
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 if varSalto = 31 or varSalto = 23 then
									 ubicacionDeMarioFil <= "11101111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 if varSalto = 39 or varSalto = 15 then
									 ubicacionDeMarioFil <= "11110111";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 if varSalto = 47 or varSalto = 7 then
									 ubicacionDeMarioFil <= "11111011";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 if varSalto = 55 then
									 ubicacionDeMarioFil <= "11111101";
									 COL_MARIO(7)	<= marioMovimiento(varMov);
									 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
									 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
									 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
									 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
									 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
									 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
									 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
									 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
									 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
									 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
									 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
									 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
									 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
									 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
									 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 else
									 COL_MARIO(7)	<= mariofilasvacias(varInicio);
									 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
									 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
									 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
									 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
									 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
									 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
									 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 end if;
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
						
						if esperarSalto = 0 then
							esperarSalto <= 7;
							if salto = '1' then
								noAutomatico <= 1;
							end if;
						end if;
				  --
				  --
				  --Else
				  --
				  --
				  else 
						case Xfil is   
							when "01111111" => 
								 COL_ESCENARIO(7) <=  fil8(var1); 
								 COL_ESCENARIO(6) <=  fil8(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil8(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil8(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil8(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil8(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil8(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil8(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6); 
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "10111111" => 
								 COL_ESCENARIO(7) <=  fil7(var1); 
								 COL_ESCENARIO(6) <=  fil7(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil7(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil7(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil7(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil7(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil7(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil7(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6) ;
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11011111" => 
								 COL_ESCENARIO(7) <=  fil6(var1); 
								 COL_ESCENARIO(6) <=  fil6(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil6(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil6(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil6(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil6(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil6(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil6(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11101111" =>  
								 COL_ESCENARIO(7) <=  fil5(var1); 
								 COL_ESCENARIO(6) <=  fil5(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil5(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil5(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil5(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil5(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil5(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil5(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
							    COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11110111" => 
								 COL_ESCENARIO(7) <=  fil4(var1); 
								 COL_ESCENARIO(6) <=  fil4(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil4(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil4(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil4(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil4(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil4(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil4(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
							when "11111011" => 
								 COL_ESCENARIO(7) <=  fil3(var1); 
								 COL_ESCENARIO(6) <=  fil3(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil3(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil3(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil3(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil3(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil3(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil3(var1 - 7);
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);		
							when "11111101" =>
								 COL_ESCENARIO(7) <=  fil2(var1); 
								 COL_ESCENARIO(6) <=  fil2(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil2(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil2(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil2(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil2(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil2(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil2(var1 - 7); 
								 COL_MARIO(7)	<= marioMovimiento(varMov);
								 COL_MARIO(6)	<= marioMovimiento(varMov - 1);
								 COL_MARIO(5)	<= marioMovimiento(varMov - 2);
								 COL_MARIO(4)	<= marioMovimiento(varMov - 3);
								 COL_MARIO(3)	<= marioMovimiento(varMov - 4);
								 COL_MARIO(2)	<= marioMovimiento(varMov - 5);
								 COL_MARIO(1)	<= marioMovimiento(varMov - 6);
								 COL_MARIO(0)	<= marioMovimiento(varMov - 7);
								 ubicacionDeMarioCol(7) <= marioMovimiento(varMov);
								 ubicacionDeMarioCol(6) <= marioMovimiento(varMov - 1);
								 ubicacionDeMarioCol(5) <= marioMovimiento(varMov - 2);
								 ubicacionDeMarioCol(4) <= marioMovimiento(varMov - 3);
								 ubicacionDeMarioCol(3) <= marioMovimiento(varMov - 4);
								 ubicacionDeMarioCol(2) <= marioMovimiento(varMov - 5);
								 ubicacionDeMarioCol(1) <= marioMovimiento(varMov - 6);
								 ubicacionDeMarioCol(0) <= marioMovimiento(varMov - 7);
								 ubicacionDeMarioFil <= "11111101";
							when "11111110" =>
								 COL_ESCENARIO(7) <=  fil1(var1); 
								 COL_ESCENARIO(6) <=  fil1(var1 - 1); 
								 COL_ESCENARIO(5) <=  fil1(var1 - 2); 
								 COL_ESCENARIO(4) <=  fil1(var1 - 3); 
								 COL_ESCENARIO(3) <=  fil1(var1 - 4); 
								 COL_ESCENARIO(2) <=  fil1(var1 - 5); 
								 COL_ESCENARIO(1) <=  fil1(var1 - 6); 
								 COL_ESCENARIO(0) <=  fil1(var1 - 7); 
								 COL_MARIO(7)	<= mariofilasvacias(varInicio);
								 COL_MARIO(6)	<= mariofilasvacias(varInicio - 1);
								 COL_MARIO(5)	<= mariofilasvacias(varInicio - 2);
								 COL_MARIO(4)	<= mariofilasvacias(varInicio - 3);
								 COL_MARIO(3)	<= mariofilasvacias(varInicio - 4);
								 COL_MARIO(2)	<= mariofilasvacias(varInicio - 5);
								 COL_MARIO(1)	<= mariofilasvacias(varInicio - 6);
								 COL_MARIO(0)	<= mariofilasvacias(varInicio - 7);
								 piso(7) <=  fil1(var1); 
								 piso(6) <=  fil1(var1 - 1); 
								 piso(5) <=  fil1(var1 - 2); 
								 piso(4) <=  fil1(var1 - 3); 
								 piso(3) <=  fil1(var1 - 4); 
								 piso(2) <=  fil1(var1 - 5); 
								 piso(1) <=  fil1(var1 - 6); 
								 piso(0) <=  fil1(var1 - 7); 
							when others => COL_ESCENARIO <= "00000000";  COL_MARIO <= "00000000";
						end case;
						
						if salto = '0' then
							noAutomatico <= 0;
						end if;
				  end if;
				  	
				  --
				  --
				  --el siguiente if es para indicar cuando y donde apareceran los enemigos
				  --ademas de desaparecer una vez se vieron en alguna ocasion
				  --
				  --
				  if Xfil = "11111101" then
						if (var1 = 134 and enemigoInvisible1 = 0) or (var1 = 82 and enemigoInvisible2 = 0) then
							enemigos <= "00000001";
							ubicacionEnemigos <= "00000001";
						elsif (var1 = 133 and enemigoInvisible1 = 0) or (var1 = 81 and enemigoInvisible2 = 0) then
							enemigos <= "00000010";
							ubicacionEnemigos <= "00000010";
						elsif (var1 = 132 and enemigoInvisible1 = 0) or (var1 = 80 and enemigoInvisible2 = 0) then
							enemigos <= "00000100";
							ubicacionEnemigos <= "00000100";
						elsif (var1 = 131 and enemigoInvisible1 = 0) or (var1 = 79 and enemigoInvisible2 = 0) then
							enemigos <= "00001000";
							ubicacionEnemigos <= "00001000";
						elsif (var1 = 130 and enemigoInvisible1 = 0) or (var1 = 78 and enemigoInvisible2 = 0) then
							enemigos <= "00010000";
							ubicacionEnemigos <= "00010000";
						elsif (var1 = 129 and enemigoInvisible1 = 0) or (var1 = 77 and enemigoInvisible2 = 0) then
							enemigos <= "00100000";
							ubicacionEnemigos <= "00100000";
						elsif (var1 = 128 and enemigoInvisible1 = 0) or (var1 = 76 and enemigoInvisible2 = 0) then
							enemigos <= "01000000";
							ubicacionEnemigos <= "01000000";
						elsif (var1 = 127 and enemigoInvisible1 = 0) or (var1 = 75 and enemigoInvisible2 = 0) then
							enemigos <= "10000000";
							ubicacionEnemigos <= "10000000";
					   elsif var1 = 126 then
							enemigos <= "00000000";
							ubicacionEnemigos <= "00000000";
							enemigoInvisible1 <= 1;
						elsif var1 = 74 then
							enemigos <= "00000000";
							ubicacionEnemigos <= "00000000";
							enemigoInvisible2 <= 1;
						else 
							enemigos <= "00000000";
					   end if;
				  elsif Xfil = "11110111" then
						if var1 = 43 and enemigoInvisible3 = 0 then 
							enemigos <= "00000001";
							ubicacionEnemigos2 <= "00000001";
						elsif var1 = 42 and enemigoInvisible3 = 0 then
							enemigos <= "00000010";
							ubicacionEnemigos2 <= "00000010";
						elsif var1 = 41 and enemigoInvisible3 = 0 then
							enemigos <= "00000100";
							ubicacionEnemigos2 <= "00000100";
						elsif var1 = 40 and enemigoInvisible3 = 0 then
							enemigos <= "00001000";
							ubicacionEnemigos2 <= "00001000";
						elsif var1 = 39 and enemigoInvisible3 = 0 then
							enemigos <= "00010000";
							ubicacionEnemigos2 <= "00010000";
						elsif var1 = 38 and enemigoInvisible3 = 0 then
							enemigos <= "00100000";
							ubicacionEnemigos2 <= "00100000";
						elsif var1 = 37 and enemigoInvisible3 = 0 then
							enemigos <= "01000000";
							ubicacionEnemigos2 <= "01000000";
						elsif var1 = 36 and enemigoInvisible3 = 0 then
							enemigos <= "10000000";
							ubicacionEnemigos2 <= "10000000";
						elsif var1 = 35 then
							enemigos <= "00000000";
							ubicacionEnemigos2 <= "00000000";
							enemigoInvisible3 <= 1;
						else
							enemigos <= "00000000";
						end if;
				  else
						enemigos <= "00000000";
				  end if;
					
				  --en caso de que mario aplasto a algun enemigo				  
				  if aplastado1 < 3 and var1 > 126 then
						enemigoInvisible1 <= 1;
						ubicacionEnemigos <= "00000000";
				  elsif aplastado1 < 3 and var1 > 74 then
						enemigoInvisible2 <= 1;
						ubicacionEnemigos <= "00000000";
				  elsif aplastado2 < 3 then
						enemigoInvisible2 <= 1;
						ubicacionEnemigos2 <= "00000000";
				  end if;
				  
				  --si mario va a tocar a un enemigo al avanzar o al retroceder, se muere xd
				  if ((ubicacionDeMarioFil = "11111101" and var1 > 74 and var1 < 135) or (ubicacionDeMarioFil = "11110111" and var1 > 35 and var1 < 44)) and 
				     ((ubicacionDeMarioCol = "01000000" and avanzar = '1' and enemigos = "00100000")
					  or (ubicacionDeMarioCol = "00100000" and avanzar = '1' and enemigos = "00010000")
					  or (ubicacionDeMarioCol = "00010000" and avanzar = '1' and enemigos = "00001000")
					  or (ubicacionDeMarioCol = "00001000" and avanzar = '1' and enemigos = "00000100")
					  or (ubicacionDeMarioCol = "00000100" and avanzar = '1' and enemigos = "00000010")
					  or (ubicacionDeMarioCol = "00000010" and avanzar = '1' and enemigos = "00000001")
					  or
					  (ubicacionDeMarioCol = "01000000" and retroceder = '1' and enemigos = "10000000")
					  or (ubicacionDeMarioCol = "00100000" and retroceder = '1' and enemigos = "01000000")
					  or (ubicacionDeMarioCol = "00010000" and retroceder = '1' and enemigos = "00100000")
					  or (ubicacionDeMarioCol = "00001000" and retroceder = '1' and enemigos = "00010000")
					  or (ubicacionDeMarioCol = "00000100" and retroceder = '1' and enemigos = "00001000")
					  or (ubicacionDeMarioCol = "00000010" and retroceder = '1' and enemigos = "00000100")) then
						marioFail <= 1;
				  end if;
				  
				  --si mario muere, se pueden volver a ver a los enemigos
				  --y se reinician todas las variables
				  if marioFail = 1 then
						enemigoInvisible1 <= 0;
						enemigoInvisible2 <= 0;
						enemigoInvisible3 <= 0;
						conteo <= "0000";
						varSalto <= 55;
						varSaltoBloques2 <= 55;
						varSaltoBloques1 <= 55;
						varInicio <= 7; 
						esperarSalto <= 7;
						esperarSaltoBloques2 <= 7;
						esperarSaltoBloques1 <= 7;
						varGolpeo1 <= 31;
						varCaida1 <= 31;
						esperarGolpeo1 <= 5;
						aplastado1 <= 3; 
						aplastado2 <= 3; 
						esperarGolpeo2 <= 3;
						iniciarCaida3 <= 3;
						varCaida2 <= 23;
						noAutomatico <= 0;
						iniciarCaida1 <= 0; 
						arriba1 <= 0;
						iniciarCaida2 <= 0; 
						arriba2 <= 0;
				  end if;
				  
				  if var1 = 7 and count = "111" and ubicacionDeMarioCol = "00000010" then
						conteo <= "0000";
				  end if;
			end if;
	 end process;
	 
	 process(conteo)
		begin
		case conteo is
			when "0000" => display <="1111110"; --0
			when "0001" => display <="0110000"; --1
			when "0010" => display <="1101101"; --2
			when "0011" => display <="1111001"; --3
			when "0100" => display <="0110011"; --4
			when "0101" => display <="1011011"; --5
			when "0110" => display <="1011111"; --6
			when "0111" => display <="1110000"; --7
			when "1000" => display <="1111111"; --8
			when "1001" => display <="1111011"; --9
			when others => display <="0000000";
		end case;
	 end process;

	 COL_ENEMIGOS <= enemigos; 
    FIL <= Xfil;

end Behavioral;