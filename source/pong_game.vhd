library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pong_pkg.all;

entity pong_game is
    port (
        clk : in std_logic;
        rst : in std_logic;

        -- inputs
        frame_tick : in std_logic;

        left_paddle_up    : in std_logic;
        left_paddle_down  : in std_logic;

        right_paddle_up   : in std_logic;
        right_paddle_down : in std_logic;

        -- outputs
        left_paddle_y : out position_t;

        right_paddle_y : out position_t;

        ball_x : out position_t;
        ball_y : out position_t;

        score_left  : out unsigned(7 downto 0);
        score_right : out unsigned(7 downto 0)
    );
end entity;

architecture rtl of pong_game is

    constant PADDLE_Y_INIT : position_t := to_unsigned(SCREEN_HEIGHT / 2, position_t'length);

    constant BALL_X_INIT : position_t := to_unsigned(SCREEN_WIDTH / 2, position_t'length);
    constant BALL_Y_INIT : position_t := to_unsigned(SCREEN_HEIGHT / 2, position_t'length);

    signal lpdl_y_r : position_t := PADDLE_Y_INIT;

    signal rpdl_y_r : position_t := PADDLE_Y_INIT;

    signal ball_x_r     : position_t;
    signal ball_y_r     : position_t;
    signal ball_x_dir_r : std_logic; -- 0 = right, 1 = left
    signal ball_y_dir_r : std_logic; -- 0 = up, 1 = down

    signal score_left_r  : unsigned(7 downto 0);
    signal score_right_r : unsigned(7 downto 0);

    -- condition signals
    signal ball_rpdl_x_hit : std_logic;
    signal ball_lpdl_x_hit : std_logic;
    signal ball_rpdl_y_hit : std_logic;
    signal ball_lpdl_y_hit : std_logic;
    signal ball_lwall_hit  : std_logic;
    signal ball_rwall_hit  : std_logic;
    signal ball_ceil_hit   : std_logic;
    signal ball_floor_hit  : std_logic;

begin

    -- outputs
    left_paddle_y <= lpdl_y_r;

    right_paddle_y <= rpdl_y_r;

    ball_x <= ball_x_r;
    ball_y <= ball_y_r;

    score_left  <= score_left_r;
    score_right <= score_right_r; 

    -- condition signals
    ball_rpdl_x_hit <= '1' when ball_x_r > (RIGHT_PADDLE_X - PADDLE_WIDTH / 2) - BALL_SPEED_X - (BALL_SIZE / 2) else '0';
    ball_lpdl_x_hit <= '1' when ball_x_r < (LEFT_PADDLE_X  + PADDLE_WIDTH / 2) + BALL_SPEED_X + (BALL_SIZE / 2) else '0';

    ball_rpdl_y_hit <= '1' when
        ball_y_r < rpdl_y_r + (PADDLE_HEIGHT / 2) + (BALL_SIZE / 2) and
        ball_y_r > rpdl_y_r - (PADDLE_HEIGHT / 2) -- - (BALL_SIZE / 2) omit for avoiding underflow
        else '0';
    ball_lpdl_y_hit <= '1' when
        ball_y_r < lpdl_y_r + (PADDLE_HEIGHT / 2) + (BALL_SIZE / 2) and
        ball_y_r > lpdl_y_r - (PADDLE_HEIGHT / 2) -- - (BALL_SIZE / 2); omit for avoiding underflow
        else '0';

    ball_lwall_hit <= '1' when ball_x_r < (BALL_SIZE / 2) + BALL_SPEED_X else '0';
    ball_rwall_hit <= '1' when ball_x_r > (SCREEN_WIDTH - BALL_SIZE / 2) - BALL_SPEED_X else '0';

    ball_ceil_hit  <= '1' when ball_y_r < BALL_SIZE / 2 + BALL_SPEED_Y else '0';
    ball_floor_hit <= '1' when ball_y_r >= (SCREEN_HEIGHT - (BALL_SIZE / 2) - BALL_SPEED_Y) else '0';

    -- main logic
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                lpdl_y_r <= PADDLE_Y_INIT;

                rpdl_y_r <= PADDLE_Y_INIT;

                ball_x_r <= BALL_X_INIT;
                ball_y_r <= BALL_Y_INIT;
                ball_x_dir_r <= '0';
                ball_y_dir_r <= '0';

                score_left_r  <= (others => '0');
                score_right_r <= (others => '0'); 

            elsif frame_tick = '1' then
                -- Update left_paddle
                if left_paddle_up = '1' and left_paddle_down = '1' then
                    lpdl_y_r <= lpdl_y_r;
                elsif left_paddle_up = '1' then
                     -- top: 0, bottom: SCREEN_HEIGHT
                    if lpdl_y_r < PADDLE_HEIGHT / 2 + PADDLE_SPEED then
                        lpdl_y_r <= to_unsigned(PADDLE_HEIGHT / 2, lpdl_y_r'length);
                    else
                        lpdl_y_r <= lpdl_y_r - PADDLE_SPEED;
                    end if;
                elsif left_paddle_down = '1' then
                     -- top: 0, bottom: SCREEN_HEIGHT
                    if lpdl_y_r >= (SCREEN_HEIGHT - (PADDLE_HEIGHT / 2) - PADDLE_SPEED) then
                        lpdl_y_r <= to_unsigned(SCREEN_HEIGHT - (PADDLE_HEIGHT / 2), lpdl_y_r'length);
                    else
                        lpdl_y_r <= lpdl_y_r + PADDLE_SPEED;
                    end if;
                end if;

                -- Update right_paddle
                if right_paddle_up = '1' and right_paddle_down = '1' then
                    rpdl_y_r <= rpdl_y_r;
                elsif right_paddle_up = '1' then
                     -- top: 0, bottom: SCREEN_HEIGHT
                    if rpdl_y_r < PADDLE_HEIGHT / 2 + PADDLE_SPEED then
                        rpdl_y_r <= to_unsigned(PADDLE_HEIGHT / 2, rpdl_y_r'length);
                    else
                        rpdl_y_r <= rpdl_y_r - PADDLE_SPEED;
                    end if;
                elsif right_paddle_down = '1' then
                     -- top: 0, bottom: SCREEN_HEIGHT
                    if rpdl_y_r >= (SCREEN_HEIGHT - (PADDLE_HEIGHT / 2) - PADDLE_SPEED) then
                        rpdl_y_r <= to_unsigned(SCREEN_HEIGHT - (PADDLE_HEIGHT / 2), rpdl_y_r'length);
                    else
                        rpdl_y_r <= rpdl_y_r + PADDLE_SPEED;
                    end if;
                end if;

                -- Update ball
                ---- x collision
                if ball_x_dir_r = '0' then -- right
                    if ball_rpdl_x_hit = '1' and ball_rpdl_y_hit = '1' then
                        ball_x_r <= to_unsigned(RIGHT_PADDLE_X - PADDLE_WIDTH / 2, ball_x_r'length);
                        ball_x_dir_r <= not ball_x_dir_r;
                    elsif ball_rwall_hit = '1' then
                        ball_x_r <= BALL_X_INIT;
                        ball_y_r <= BALL_Y_INIT;
                        score_left_r <= score_left_r + 1;
                    else
                        ball_x_r <= ball_x_r + BALL_SPEED_X;
                    end if;
                else  -- left
                    if ball_lpdl_x_hit = '1' and ball_lpdl_y_hit = '1' then
                        ball_x_r <= to_unsigned(LEFT_PADDLE_X + PADDLE_WIDTH / 2, ball_x_r'length);
                        ball_x_dir_r <= not ball_x_dir_r;
                    elsif ball_lwall_hit = '1' then
                        ball_x_r <= BALL_X_INIT;
                        ball_y_r <= BALL_Y_INIT;
                        score_right_r <= score_right_r + 1;
                    else
                        ball_x_r <= ball_x_r - BALL_SPEED_X;
                    end if;
                end if;

                ---- y collision
                if ball_y_dir_r = '0' then -- up
                    if ball_ceil_hit = '1' then
                        ball_y_r <= to_unsigned(BALL_SIZE / 2, ball_y_r'length);
                        ball_y_dir_r <= not ball_y_dir_r;
                    else
                        ball_y_r <= ball_y_r - BALL_SPEED_Y;
                    end if;
                else -- down
                    if ball_floor_hit = '1' then
                        ball_y_r <= to_unsigned(SCREEN_HEIGHT - (BALL_SIZE / 2), ball_y_r'length);
                        ball_y_dir_r <= not ball_y_dir_r;
                    else
                        ball_y_r <= ball_y_r + BALL_SPEED_Y;
                    end if;
                end if;
            end if;
        end if;
    end process;

end architecture;
