library ieee;
use ieee.std_logic_1164.all;

entity seq_rec is
  port(
    KEY  : in std_logic_vector(1 downto 0);
    SW   : in std_logic_vector(9 downto 0);
    LEDR : out std_logic_vector(9 downto 0);
    HEX0 : out std_logic_vector(6 downto 0)
  );
end seq_rec;

architecture process_3 of seq_rec is
  type state_type is (A, B, C, D, E);
  signal state, next_state : state_type;

  -- Código para exibir o estado no HEX
  signal state_code : std_logic_vector(3 downto 0);

  -- Função para converter número binário para segmentos do display 7 segmentos (HEX)
  function to_7seg(bin: std_logic_vector(3 downto 0)) return std_logic_vector is
    variable seg: std_logic_vector(6 downto 0);
  begin
    case bin is
      when "0000" => seg := "0001000"; -- 0
      when "0001" => seg := "0000011"; -- 1
      when "0010" => seg := "1000110"; -- 2
      when "0011" => seg := "0100001"; -- 3
      when "0100" => seg := "0000110"; -- 4
      when "0101" => seg := "0010010"; -- 5
      when "0110" => seg := "0000010"; -- 6
      when "0111" => seg := "1111000"; -- 7
      when "1000" => seg := "0000000"; -- 8
      when "1001" => seg := "0010000"; -- 9
      when others => seg := "1111111"; -- display apagado
    end case;
    return seg;
  end function;

begin

  -- Processo de atualização do estado
  state_register: process(KEY(0), KEY(1))
  begin
    if KEY(1) = '0' then
      state <= A;
    elsif rising_edge(KEY(0)) then
      state <= next_state;
    end if;
  end process;

  -- Próximo estado baseado no estado atual e no SW(0) direto
  next_state_func: process(state, SW)
  begin
    case state is
      when A =>
        if SW(0) = '1' then
          next_state <= B;
        else
          next_state <= A;
        end if;

      when B =>
        if SW(0) = '1' then
          next_state <= C;
        else
          next_state <= A;
        end if;

      when C =>
        if SW(0) = '1' then
          next_state <= C;
        else
          next_state <= D;
        end if;

      when D =>
        if SW(0) = '1' then
          next_state <= E;
        else
          next_state <= A;
        end if;

      when E =>
        if SW(0) = '1' then
          next_state <= C;
        else
          next_state <= A;
        end if;
    end case;
  end process;

  -- Saída LED baseada no estado (Moore)
  output_func: process(state)
  begin
    LEDR <= (others => '0');
    if state = E then
      LEDR(0) <= '1';
    end if;
  end process;

  -- Converte o estado para código numérico para exibir no HEX0
  process(state)
  begin
    case state is
      when A => state_code <= "0000";
      when B => state_code <= "0001";
      when C => state_code <= "0010";
      when D => state_code <= "0011";
      when E => state_code <= "0100";
      when others => state_code <= "1111";
    end case;
  end process;

  -- Converte o código para segmentos do display 7 segmentos
  HEX0 <= to_7seg(state_code);

end process_3;
