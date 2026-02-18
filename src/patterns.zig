pub const Glider = struct {
    pub const name = "Glider";
    pub const description = "A simple spaceship that moves diagonally";
    pub const period = 4;
    pub const speed = "c/4 diagonal";
    pub const pattern =
        \\..O
        \\O.O
        \\.OO
    ;
};

pub const LWSS = struct {
    pub const name = "Lightweight Spaceship";
    pub const description = "Smallest spaceship that moves orthogonally";
    pub const period = 4;
    pub const speed = "c/2 orthogonal";
    pub const pattern =
        \\O..O.
        \\.....
        \\O...O
        \\OOOO.
    ;
};

pub const MWSS = struct {
    pub const name = "Middleweight Spaceship";
    pub const description = "Medium-sized orthogonal spaceship";
    pub const period = 4;
    pub const speed = "c/2 orthogonal";
    pub const pattern =
        \\.O...O
        \\......
        \\O.....
        \\O....O
        \\.OOOO.
    ;
};

pub const HWSS = struct {
    pub const name = "Heavyweight Spaceship";
    pub const description = "Largest orthogonal spaceship";
    pub const period = 4;
    pub const speed = "c/2 orthogonal";
    pub const pattern =
        \\..OO.
        \\.O..O
        \\.....
        \\.O...
        \\O....
        \\O...O
        \\.OOO.
    ;
};

pub const GliderGun = struct {
    pub const name = "Gosper Glider Gun";
    pub const description = "Period-30 oscillator that emits gliders";
    pub const period = 30;
    pub const pattern =
        \\........................O...........
        \\......................O.O...........
        \\............OO......OO............OO
        \\...........O...O....OO............OO
        \\OO........O.....O...OO...............
        \\OO........O...O.OO....O.O...........
        \\..........O.....O.......O...........
        \\...........O...O....................
        \\............OO......................
    ;
};
