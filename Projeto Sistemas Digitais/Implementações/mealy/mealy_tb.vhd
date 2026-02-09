library ieee;
use ieee.std_logic_1164.all;

entity mealy_tb is
end mealy_tb;

architecture sim of mealy_tb is
  -- Sinais de ligação com o DUT
  signal KEY  : std_logic_vector(1 downto 0) := (others => '1'); -- KEY(0)=clk, KEY(1)=reset
  signal SW   : std_logic_vector(9 downto 0) := (others => '0');
  signal LEDR : std_logic_vector(9 downto 0);
  signal HEX0 : std_logic_vector(6 downto 0);

begin
  -- Instância do DUT
  uut: entity work.seq_rec(process_3)
    port map(
      KEY  => KEY,
      SW   => SW,
      LEDR => LEDR,
      HEX0 => HEX0
    );

  -- Geração de clock de 20ns (50 MHz)
  clk_process: process
  begin
    KEY(0) <= '0';
    wait for 10 ns;
    KEY(0) <= '1';
    wait for 10 ns;
  end process;

  -- Estímulos
  stim_proc: process
  begin
    -- Reset
    KEY(1) <= '0';
    wait for 25 ns;
    KEY(1) <= '1';

    -- Enviar sequência 1101
    SW(0) <= '1'; wait for 20 ns;  -- 1
    SW(0) <= '1'; wait for 20 ns;  -- 1
    SW(0) <= '0'; wait for 20 ns;  -- 0
    SW(0) <= '1'; wait for 20 ns;  -- 1 -> LEDR(0) deve acender

    -- Sequência extra para testar sobreposição
    SW(0) <= '1'; wait for 20 ns;
    SW(0) <= '0'; wait for 20 ns;
    SW(0) <= '1'; wait for 20 ns;
    SW(0) <= '1'; wait for 20 ns;
    SW(0) <= '0'; wait for 20 ns;
    SW(0) <= '1'; wait for 20 ns;

    wait; -- Espera até o tempo definido no GHDL
  end process;

end sim;
