library ieee;
use ieee.std_logic_1164.all;

entity debounce is
    port (
        clk : in  std_logic;

        dirty_signal : in  std_logic;
        clean_signal : out std_logic
    );
end entity;

architecture rtl of debounce is

    constant MAX_COUNT : natural := 1000000; -- 1000000 cycles / 100 MHz = 10 ms

    signal prev_signal  : std_logic := '0';
    signal stable_count : natural range 0 to MAX_COUNT := 0;

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if prev_signal /= dirty_signal then
                prev_signal <= dirty_signal;
                stable_count <= 0;
            else
                if stable_count < MAX_COUNT then
                    stable_count <= stable_count + 1;
                else
                    clean_signal <= prev_signal;
                end if;
            end if;
        end if;
    end process;

end architecture;
