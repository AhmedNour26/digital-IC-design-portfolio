module q5;

typedef bit [6:0] data_t;

typedef struct {
    data_t header;
    data_t cmd;
    data_t data;
    data_t crc;
} packet;

packet my_packet;

initial begin
    my_packet.header = 7'h5A;
end

endmodule