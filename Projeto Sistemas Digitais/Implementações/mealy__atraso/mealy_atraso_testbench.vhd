library ieee;
use ieee.std_logic_1164.all;

entity mealy_atraso_testbench is
end mealy_atraso_testbench;

architecture sim of mealy_atraso_testbench is
  -- Sinais para conectar à UUT (Unit Under Test)
  signal KEY  : std_logic_vector(1 downto 0) := (others => '1'); -- KEY(0) = clk, KEY(1) = reset
  signal SW   : std_logic_vector(9 downto 0) := (others => '0');
  signal LEDR : std_logic_vector(9 downto 0);
  signal HEX0 : std_logic_vector(6 downto 0);

begin
  -- Instancia o DUT
uut: entity work.seq_rec(process_3)
    port map(
      KEY  => KEY,
      SW   => SW,
      LEDR => LEDR,
      HEX0 => HEX0
    );


  -- Clock automático
  clk_process: process
  begin
    KEY(0) <= '1';
    wait for 10 ns;
    KEY(0) <= '0';
    wait for 10 ns;
  end process;

  -- Estímulos
  stim_proc: process
  begin
    KEY(1) <= '0';   -- Reset ativo
    wait for 25 ns;
    KEY(1) <= '1';   -- Libera reset

    -- Sequência "1 1 0 1"
    SW(0) <= '1'; wait for 20 ns;
    SW(0) <= '1'; wait for 20 ns;
    SW(0) <= '0'; wait for 20 ns;
    SW(0) <= '1'; wait for 20 ns;

    -- Extras
    SW(0) <= '0'; wait for 40 ns;
    SW(0) <= '1'; wait for 20 ns;
    SW(0) <= '0'; wait for 20 ns;

    wait;
  end process;
end sim;
