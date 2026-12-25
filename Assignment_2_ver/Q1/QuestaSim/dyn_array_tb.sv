module dyn_array_tb;
  int dyn_arr1[];
  int dyn_arr2[];

  initial begin
    dyn_arr2 = new[6];
    dyn_arr2 = '{9,1,8,3,4,4};

    dyn_arr1 = new[6];
    foreach (dyn_arr1[i]) begin
      dyn_arr1[i] = i;
    end

    $display("dyn_arr1= %p, size= %0d", dyn_arr1, dyn_arr1.size());

    dyn_arr1.delete();
    dyn_arr2.reverse();
    $display("reverse: %p", dyn_arr2);

    dyn_arr2.sort();
    $display("sort: %p", dyn_arr2);

    dyn_arr2.rsort();
    $display("rsort: %p", dyn_arr2);

    dyn_arr2.shuffle();
    $display("shuffle: %p", dyn_arr2);

    $stop;
  end

endmodule
