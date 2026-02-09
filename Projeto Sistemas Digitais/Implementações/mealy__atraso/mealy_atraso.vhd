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
  type state_type is (A, B, C, D);
  signal state, next_state : state_type;

  -- Sincronizador do switch (1 flip-flop)
  signal sw_sync : std_logic;

  signal state_code : std_logic_vector(3 downto 0);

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

  -- Sincroniza o switch (1 flip-flop)
  sync_sw: process(KEY(0), KEY(1))
  begin
    if KEY(1) = '0' then
      sw_sync <= '0';
    elsif rising_edge(KEY(0)) then
      sw_sync <= SW(0);
    end if;
  end process;

  -- Atualiza o estado
  state_register: process(KEY(0), KEY(1))
  begin
    if KEY(1) = '0' then
      state <= A;
    elsif rising_edge(KEY(0)) then
      state <= next_state;
    end if;
  end process;

  -- Próximo estado usando sw_sync
  next_state_func: process(state, sw_sync)
  begin
    case state is
      when A =>
        if sw_sync = '1' then
          next_state <= B;
        else
          next_state <= A;
        end if;

      when B =>
        if sw_sync = '1' then
          next_state <= C;
        else
          next_state <= A;
        end if;

      when C =>
        if sw_sync = '1' then
          next_state <= C;
        else
          next_state <= D;
        end if;

      when D =>
        if sw_sync = '1' then
          next_state <= B;
        else
          next_state <= A;
        end if;
    end case;
  end process;

  -- Saída depende do estado e da entrada sincronizada (Mealy)
  output_func: process(state, sw_sync)
  begin
    LEDR <= (others => '0');
    if (state = D and sw_sync = '1') then
      LEDR(0) <= '1';
    end if;
  end process;

  -- Código para o HEX
  process(state)
  begin
    case state is
      when A => state_code <= "0000";
      when B => state_code <= "0001";
      when C => state_code <= "0010";
      when D => state_code <= "0011";
      when others => state_code <= "1111";
    end case;
  end process;

  HEX0 <= to_7seg(state_code);

end process_3;
