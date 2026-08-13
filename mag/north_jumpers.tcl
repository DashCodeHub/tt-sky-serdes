# north_jumpers_v3.tcl -- dual 0.47um vias, 0.65um tracks, 6 tracks pitch 0.95
# ---- erase previous jumpers (template pins at 224.76+ protected) ----
box 5um 216.60um 155um 224.74um
erase met2
erase met3
erase met4
erase via2
erase via3
#
# ---- uio_oe[7]: macro x=14.79  template x=30.97  track y=217.6
box 14.650um 216.60um 14.930um 218.250um
paint met2
box 13.990um 217.600um 15.590um 218.250um
paint met2
paint met3
box 14.080um 217.690um 14.550um 218.160um
paint via2
box 15.030um 217.690um 15.500um 218.160um
paint via2
box 13.990um 217.600um 31.770um 218.250um
paint met3
box 30.170um 217.600um 31.770um 218.250um
paint met3
paint met4
box 30.260um 217.690um 30.730um 218.160um
paint via3
box 31.210um 217.690um 31.680um 218.160um
paint via3
box 30.735um 217.600um 31.205um 225.40um
paint met4
# ---- uio_oe[6]: macro x=18.01  template x=33.73  track y=218.55
box 17.870um 216.60um 18.150um 219.200um
paint met2
box 17.210um 218.550um 18.810um 219.200um
paint met2
paint met3
box 17.300um 218.640um 17.770um 219.110um
paint via2
box 18.250um 218.640um 18.720um 219.110um
paint via2
box 17.210um 218.550um 34.530um 219.200um
paint met3
box 32.930um 218.550um 34.530um 219.200um
paint met3
paint met4
box 33.020um 218.640um 33.490um 219.110um
paint via3
box 33.970um 218.640um 34.440um 219.110um
paint via3
box 33.495um 218.550um 33.965um 225.40um
paint met4
# ---- uio_oe[5]: macro x=21.23  template x=36.49  track y=219.5
box 21.090um 216.60um 21.370um 220.150um
paint met2
box 20.430um 219.500um 22.030um 220.150um
paint met2
paint met3
box 20.520um 219.590um 20.990um 220.060um
paint via2
box 21.470um 219.590um 21.940um 220.060um
paint via2
box 20.430um 219.500um 37.290um 220.150um
paint met3
box 35.690um 219.500um 37.290um 220.150um
paint met3
paint met4
box 35.780um 219.590um 36.250um 220.060um
paint via3
box 36.730um 219.590um 37.200um 220.060um
paint via3
box 36.255um 219.500um 36.725um 225.40um
paint met4
# ---- uio_oe[4]: macro x=24.45  template x=39.25  track y=220.45
box 24.310um 216.60um 24.590um 221.100um
paint met2
box 23.650um 220.450um 25.250um 221.100um
paint met2
paint met3
box 23.740um 220.540um 24.210um 221.010um
paint via2
box 24.690um 220.540um 25.160um 221.010um
paint via2
box 23.650um 220.450um 40.050um 221.100um
paint met3
box 38.450um 220.450um 40.050um 221.100um
paint met3
paint met4
box 38.540um 220.540um 39.010um 221.010um
paint via3
box 39.490um 220.540um 39.960um 221.010um
paint via3
box 39.015um 220.450um 39.485um 225.40um
paint met4
# ---- uio_oe[3]: macro x=27.67  template x=42.01  track y=221.4
box 27.530um 216.60um 27.810um 222.050um
paint met2
box 26.870um 221.400um 28.470um 222.050um
paint met2
paint met3
box 26.960um 221.490um 27.430um 221.960um
paint via2
box 27.910um 221.490um 28.380um 221.960um
paint via2
box 26.870um 221.400um 42.810um 222.050um
paint met3
box 41.210um 221.400um 42.810um 222.050um
paint met3
paint met4
box 41.300um 221.490um 41.770um 221.960um
paint via3
box 42.250um 221.490um 42.720um 221.960um
paint via3
box 41.775um 221.400um 42.245um 225.40um
paint met4
# ---- uio_oe[2]: macro x=30.89  template x=44.77  track y=222.35
box 30.750um 216.60um 31.030um 223.000um
paint met2
box 30.090um 222.350um 31.690um 223.000um
paint met2
paint met3
box 30.180um 222.440um 30.650um 222.910um
paint via2
box 31.130um 222.440um 31.600um 222.910um
paint via2
box 30.090um 222.350um 45.570um 223.000um
paint met3
box 43.970um 222.350um 45.570um 223.000um
paint met3
paint met4
box 44.060um 222.440um 44.530um 222.910um
paint via3
box 45.010um 222.440um 45.480um 222.910um
paint via3
box 44.535um 222.350um 45.005um 225.40um
paint met4
# ---- uio_oe[1]: macro x=34.11  template x=47.53  track y=217.6
box 33.970um 216.60um 34.250um 218.250um
paint met2
box 33.310um 217.600um 34.910um 218.250um
paint met2
paint met3
box 33.400um 217.690um 33.870um 218.160um
paint via2
box 34.350um 217.690um 34.820um 218.160um
paint via2
box 33.310um 217.600um 48.330um 218.250um
paint met3
box 46.730um 217.600um 48.330um 218.250um
paint met3
paint met4
box 46.820um 217.690um 47.290um 218.160um
paint via3
box 47.770um 217.690um 48.240um 218.160um
paint via3
box 47.295um 217.600um 47.765um 225.40um
paint met4
# ---- uio_oe[0]: macro x=37.33  template x=50.29  track y=218.55
box 37.190um 216.60um 37.470um 219.200um
paint met2
box 36.530um 218.550um 38.130um 219.200um
paint met2
paint met3
box 36.620um 218.640um 37.090um 219.110um
paint via2
box 37.570um 218.640um 38.040um 219.110um
paint via2
box 36.530um 218.550um 51.090um 219.200um
paint met3
box 49.490um 218.550um 51.090um 219.200um
paint met3
paint met4
box 49.580um 218.640um 50.050um 219.110um
paint via3
box 50.530um 218.640um 51.000um 219.110um
paint via3
box 50.055um 218.550um 50.525um 225.40um
paint met4
# ---- uio_out[7]: macro x=40.55  template x=53.05  track y=219.5
box 40.410um 216.60um 40.690um 220.150um
paint met2
box 39.750um 219.500um 41.350um 220.150um
paint met2
paint met3
box 39.840um 219.590um 40.310um 220.060um
paint via2
box 40.790um 219.590um 41.260um 220.060um
paint via2
box 39.750um 219.500um 53.850um 220.150um
paint met3
box 52.250um 219.500um 53.850um 220.150um
paint met3
paint met4
box 52.340um 219.590um 52.810um 220.060um
paint via3
box 53.290um 219.590um 53.760um 220.060um
paint via3
box 52.815um 219.500um 53.285um 225.40um
paint met4
# ---- uio_out[6]: macro x=43.77  template x=55.81  track y=220.45
box 43.630um 216.60um 43.910um 221.100um
paint met2
box 42.970um 220.450um 44.570um 221.100um
paint met2
paint met3
box 43.060um 220.540um 43.530um 221.010um
paint via2
box 44.010um 220.540um 44.480um 221.010um
paint via2
box 42.970um 220.450um 56.610um 221.100um
paint met3
box 55.010um 220.450um 56.610um 221.100um
paint met3
paint met4
box 55.100um 220.540um 55.570um 221.010um
paint via3
box 56.050um 220.540um 56.520um 221.010um
paint via3
box 55.575um 220.450um 56.045um 225.40um
paint met4
# ---- uio_out[5]: macro x=46.99  template x=58.57  track y=221.4
box 46.850um 216.60um 47.130um 222.050um
paint met2
box 46.190um 221.400um 47.790um 222.050um
paint met2
paint met3
box 46.280um 221.490um 46.750um 221.960um
paint via2
box 47.230um 221.490um 47.700um 221.960um
paint via2
box 46.190um 221.400um 59.370um 222.050um
paint met3
box 57.770um 221.400um 59.370um 222.050um
paint met3
paint met4
box 57.860um 221.490um 58.330um 221.960um
paint via3
box 58.810um 221.490um 59.280um 221.960um
paint via3
box 58.335um 221.400um 58.805um 225.40um
paint met4
# ---- uio_out[4]: macro x=50.21  template x=61.33  track y=222.35
box 50.070um 216.60um 50.350um 223.000um
paint met2
box 49.410um 222.350um 51.010um 223.000um
paint met2
paint met3
box 49.500um 222.440um 49.970um 222.910um
paint via2
box 50.450um 222.440um 50.920um 222.910um
paint via2
box 49.410um 222.350um 62.130um 223.000um
paint met3
box 60.530um 222.350um 62.130um 223.000um
paint met3
paint met4
box 60.620um 222.440um 61.090um 222.910um
paint via3
box 61.570um 222.440um 62.040um 222.910um
paint via3
box 61.095um 222.350um 61.565um 225.40um
paint met4
# ---- uio_out[3]: macro x=53.43  template x=64.09  track y=217.6
box 53.290um 216.60um 53.570um 218.250um
paint met2
box 52.630um 217.600um 54.230um 218.250um
paint met2
paint met3
box 52.720um 217.690um 53.190um 218.160um
paint via2
box 53.670um 217.690um 54.140um 218.160um
paint via2
box 52.630um 217.600um 64.890um 218.250um
paint met3
box 63.290um 217.600um 64.890um 218.250um
paint met3
paint met4
box 63.380um 217.690um 63.850um 218.160um
paint via3
box 64.330um 217.690um 64.800um 218.160um
paint via3
box 63.855um 217.600um 64.325um 225.40um
paint met4
# ---- uio_out[2]: macro x=56.65  template x=66.85  track y=218.55
box 56.510um 216.60um 56.790um 219.200um
paint met2
box 55.850um 218.550um 57.450um 219.200um
paint met2
paint met3
box 55.940um 218.640um 56.410um 219.110um
paint via2
box 56.890um 218.640um 57.360um 219.110um
paint via2
box 55.850um 218.550um 67.650um 219.200um
paint met3
box 66.050um 218.550um 67.650um 219.200um
paint met3
paint met4
box 66.140um 218.640um 66.610um 219.110um
paint via3
box 67.090um 218.640um 67.560um 219.110um
paint via3
box 66.615um 218.550um 67.085um 225.40um
paint met4
# ---- uio_out[1]: macro x=59.87  template x=69.61  track y=219.5
box 59.730um 216.60um 60.010um 220.150um
paint met2
box 59.070um 219.500um 60.670um 220.150um
paint met2
paint met3
box 59.160um 219.590um 59.630um 220.060um
paint via2
box 60.110um 219.590um 60.580um 220.060um
paint via2
box 59.070um 219.500um 70.410um 220.150um
paint met3
box 68.810um 219.500um 70.410um 220.150um
paint met3
paint met4
box 68.900um 219.590um 69.370um 220.060um
paint via3
box 69.850um 219.590um 70.320um 220.060um
paint via3
box 69.375um 219.500um 69.845um 225.40um
paint met4
# ---- uio_out[0]: macro x=63.09  template x=72.37  track y=220.45
box 62.950um 216.60um 63.230um 221.100um
paint met2
box 62.290um 220.450um 63.890um 221.100um
paint met2
paint met3
box 62.380um 220.540um 62.850um 221.010um
paint via2
box 63.330um 220.540um 63.800um 221.010um
paint via2
box 62.290um 220.450um 73.170um 221.100um
paint met3
box 71.570um 220.450um 73.170um 221.100um
paint met3
paint met4
box 71.660um 220.540um 72.130um 221.010um
paint via3
box 72.610um 220.540um 73.080um 221.010um
paint via3
box 72.135um 220.450um 72.605um 225.40um
paint met4
# ---- uo_out[7]: macro x=66.31  template x=75.13  track y=221.4
box 66.170um 216.60um 66.450um 222.050um
paint met2
box 65.510um 221.400um 67.110um 222.050um
paint met2
paint met3
box 65.600um 221.490um 66.070um 221.960um
paint via2
box 66.550um 221.490um 67.020um 221.960um
paint via2
box 65.510um 221.400um 75.930um 222.050um
paint met3
box 74.330um 221.400um 75.930um 222.050um
paint met3
paint met4
box 74.420um 221.490um 74.890um 221.960um
paint via3
box 75.370um 221.490um 75.840um 221.960um
paint via3
box 74.895um 221.400um 75.365um 225.40um
paint met4
# ---- uo_out[6]: macro x=69.53  template x=77.89  track y=222.35
box 69.390um 216.60um 69.670um 223.000um
paint met2
box 68.730um 222.350um 70.330um 223.000um
paint met2
paint met3
box 68.820um 222.440um 69.290um 222.910um
paint via2
box 69.770um 222.440um 70.240um 222.910um
paint via2
box 68.730um 222.350um 78.690um 223.000um
paint met3
box 77.090um 222.350um 78.690um 223.000um
paint met3
paint met4
box 77.180um 222.440um 77.650um 222.910um
paint via3
box 78.130um 222.440um 78.600um 222.910um
paint via3
box 77.655um 222.350um 78.125um 225.40um
paint met4
# ---- uo_out[5]: macro x=72.75  template x=80.65  track y=217.6
box 72.610um 216.60um 72.890um 218.250um
paint met2
box 71.950um 217.600um 73.550um 218.250um
paint met2
paint met3
box 72.040um 217.690um 72.510um 218.160um
paint via2
box 72.990um 217.690um 73.460um 218.160um
paint via2
box 71.950um 217.600um 81.450um 218.250um
paint met3
box 79.850um 217.600um 81.450um 218.250um
paint met3
paint met4
box 79.940um 217.690um 80.410um 218.160um
paint via3
box 80.890um 217.690um 81.360um 218.160um
paint via3
box 80.415um 217.600um 80.885um 225.40um
paint met4
# ---- uo_out[4]: macro x=75.97  template x=83.41  track y=218.55
box 75.830um 216.60um 76.110um 219.200um
paint met2
box 75.170um 218.550um 76.770um 219.200um
paint met2
paint met3
box 75.260um 218.640um 75.730um 219.110um
paint via2
box 76.210um 218.640um 76.680um 219.110um
paint via2
box 75.170um 218.550um 84.210um 219.200um
paint met3
box 82.610um 218.550um 84.210um 219.200um
paint met3
paint met4
box 82.700um 218.640um 83.170um 219.110um
paint via3
box 83.650um 218.640um 84.120um 219.110um
paint via3
box 83.175um 218.550um 83.645um 225.40um
paint met4
# ---- uo_out[3]: macro x=79.19  template x=86.17  track y=219.5
box 79.050um 216.60um 79.330um 220.150um
paint met2
box 78.390um 219.500um 79.990um 220.150um
paint met2
paint met3
box 78.480um 219.590um 78.950um 220.060um
paint via2
box 79.430um 219.590um 79.900um 220.060um
paint via2
box 78.390um 219.500um 86.970um 220.150um
paint met3
box 85.370um 219.500um 86.970um 220.150um
paint met3
paint met4
box 85.460um 219.590um 85.930um 220.060um
paint via3
box 86.410um 219.590um 86.880um 220.060um
paint via3
box 85.935um 219.500um 86.405um 225.40um
paint met4
# ---- uo_out[2]: macro x=82.41  template x=88.93  track y=220.45
box 82.270um 216.60um 82.550um 221.100um
paint met2
box 81.610um 220.450um 83.210um 221.100um
paint met2
paint met3
box 81.700um 220.540um 82.170um 221.010um
paint via2
box 82.650um 220.540um 83.120um 221.010um
paint via2
box 81.610um 220.450um 89.730um 221.100um
paint met3
box 88.130um 220.450um 89.730um 221.100um
paint met3
paint met4
box 88.220um 220.540um 88.690um 221.010um
paint via3
box 89.170um 220.540um 89.640um 221.010um
paint via3
box 88.695um 220.450um 89.165um 225.40um
paint met4
# ---- uo_out[1]: macro x=85.63  template x=91.69  track y=221.4
box 85.490um 216.60um 85.770um 222.050um
paint met2
box 84.830um 221.400um 86.430um 222.050um
paint met2
paint met3
box 84.920um 221.490um 85.390um 221.960um
paint via2
box 85.870um 221.490um 86.340um 221.960um
paint via2
box 84.830um 221.400um 92.490um 222.050um
paint met3
box 90.890um 221.400um 92.490um 222.050um
paint met3
paint met4
box 90.980um 221.490um 91.450um 221.960um
paint via3
box 91.930um 221.490um 92.400um 221.960um
paint via3
box 91.455um 221.400um 91.925um 225.40um
paint met4
# ---- uo_out[0]: macro x=88.85  template x=94.45  track y=222.35
box 88.710um 216.60um 88.990um 223.000um
paint met2
box 88.050um 222.350um 89.650um 223.000um
paint met2
paint met3
box 88.140um 222.440um 88.610um 222.910um
paint via2
box 89.090um 222.440um 89.560um 222.910um
paint via2
box 88.050um 222.350um 95.250um 223.000um
paint met3
box 93.650um 222.350um 95.250um 223.000um
paint met3
paint met4
box 93.740um 222.440um 94.210um 222.910um
paint via3
box 94.690um 222.440um 95.160um 222.910um
paint via3
box 94.215um 222.350um 94.685um 225.40um
paint met4
# ---- uio_in[7]: macro x=92.07  template x=97.21  track y=217.6
box 91.930um 216.60um 92.210um 218.250um
paint met2
box 91.270um 217.600um 92.870um 218.250um
paint met2
paint met3
box 91.360um 217.690um 91.830um 218.160um
paint via2
box 92.310um 217.690um 92.780um 218.160um
paint via2
box 91.270um 217.600um 98.010um 218.250um
paint met3
box 96.410um 217.600um 98.010um 218.250um
paint met3
paint met4
box 96.500um 217.690um 96.970um 218.160um
paint via3
box 97.450um 217.690um 97.920um 218.160um
paint via3
box 96.975um 217.600um 97.445um 225.40um
paint met4
# ---- uio_in[6]: macro x=95.29  template x=99.97  track y=218.55
box 95.150um 216.60um 95.430um 219.200um
paint met2
box 94.490um 218.550um 96.090um 219.200um
paint met2
paint met3
box 94.580um 218.640um 95.050um 219.110um
paint via2
box 95.530um 218.640um 96.000um 219.110um
paint via2
box 94.490um 218.550um 100.770um 219.200um
paint met3
box 99.170um 218.550um 100.770um 219.200um
paint met3
paint met4
box 99.260um 218.640um 99.730um 219.110um
paint via3
box 100.210um 218.640um 100.680um 219.110um
paint via3
box 99.735um 218.550um 100.205um 225.40um
paint met4
# ---- uio_in[5]: macro x=98.51  template x=102.73  track y=219.5
box 98.370um 216.60um 98.650um 220.150um
paint met2
box 97.710um 219.500um 99.310um 220.150um
paint met2
paint met3
box 97.800um 219.590um 98.270um 220.060um
paint via2
box 98.750um 219.590um 99.220um 220.060um
paint via2
box 97.710um 219.500um 103.530um 220.150um
paint met3
box 101.930um 219.500um 103.530um 220.150um
paint met3
paint met4
box 102.020um 219.590um 102.490um 220.060um
paint via3
box 102.970um 219.590um 103.440um 220.060um
paint via3
box 102.495um 219.500um 102.965um 225.40um
paint met4
# ---- uio_in[4]: macro x=101.73  template x=105.49  track y=220.45
box 101.590um 216.60um 101.870um 221.100um
paint met2
box 100.930um 220.450um 102.530um 221.100um
paint met2
paint met3
box 101.020um 220.540um 101.490um 221.010um
paint via2
box 101.970um 220.540um 102.440um 221.010um
paint via2
box 100.930um 220.450um 106.290um 221.100um
paint met3
box 104.690um 220.450um 106.290um 221.100um
paint met3
paint met4
box 104.780um 220.540um 105.250um 221.010um
paint via3
box 105.730um 220.540um 106.200um 221.010um
paint via3
box 105.255um 220.450um 105.725um 225.40um
paint met4
# ---- uio_in[3]: macro x=104.95  template x=108.25  track y=221.4
box 104.810um 216.60um 105.090um 222.050um
paint met2
box 104.150um 221.400um 105.750um 222.050um
paint met2
paint met3
box 104.240um 221.490um 104.710um 221.960um
paint via2
box 105.190um 221.490um 105.660um 221.960um
paint via2
box 104.150um 221.400um 109.050um 222.050um
paint met3
box 107.450um 221.400um 109.050um 222.050um
paint met3
paint met4
box 107.540um 221.490um 108.010um 221.960um
paint via3
box 108.490um 221.490um 108.960um 221.960um
paint via3
box 108.015um 221.400um 108.485um 225.40um
paint met4
# ---- uio_in[2]: macro x=108.17  template x=111.01  track y=222.35
box 108.030um 216.60um 108.310um 223.000um
paint met2
box 107.370um 222.350um 108.970um 223.000um
paint met2
paint met3
box 107.460um 222.440um 107.930um 222.910um
paint via2
box 108.410um 222.440um 108.880um 222.910um
paint via2
box 107.370um 222.350um 111.810um 223.000um
paint met3
box 110.210um 222.350um 111.810um 223.000um
paint met3
paint met4
box 110.300um 222.440um 110.770um 222.910um
paint via3
box 111.250um 222.440um 111.720um 222.910um
paint via3
box 110.775um 222.350um 111.245um 225.40um
paint met4
# ---- uio_in[1]: macro x=111.39  template x=113.77  track y=217.6
box 111.250um 216.60um 111.530um 218.250um
paint met2
box 110.590um 217.600um 112.190um 218.250um
paint met2
paint met3
box 110.680um 217.690um 111.150um 218.160um
paint via2
box 111.630um 217.690um 112.100um 218.160um
paint via2
box 110.590um 217.600um 114.570um 218.250um
paint met3
box 112.970um 217.600um 114.570um 218.250um
paint met3
paint met4
box 113.060um 217.690um 113.530um 218.160um
paint via3
box 114.010um 217.690um 114.480um 218.160um
paint via3
box 113.535um 217.600um 114.005um 225.40um
paint met4
# ---- uio_in[0]: macro x=114.61  template x=116.53  track y=218.55
box 114.470um 216.60um 114.750um 219.200um
paint met2
box 113.810um 218.550um 115.410um 219.200um
paint met2
paint met3
box 113.900um 218.640um 114.370um 219.110um
paint via2
box 114.850um 218.640um 115.320um 219.110um
paint via2
box 113.810um 218.550um 117.330um 219.200um
paint met3
box 115.730um 218.550um 117.330um 219.200um
paint met3
paint met4
box 115.820um 218.640um 116.290um 219.110um
paint via3
box 116.770um 218.640um 117.240um 219.110um
paint via3
box 116.295um 218.550um 116.765um 225.40um
paint met4
# ---- ui_in[7]: macro x=117.83  template x=119.29  track y=219.5
box 117.690um 216.60um 117.970um 220.150um
paint met2
box 117.030um 219.500um 118.630um 220.150um
paint met2
paint met3
box 117.120um 219.590um 117.590um 220.060um
paint via2
box 118.070um 219.590um 118.540um 220.060um
paint via2
box 117.030um 219.500um 120.090um 220.150um
paint met3
box 118.490um 219.500um 120.090um 220.150um
paint met3
paint met4
box 118.580um 219.590um 119.050um 220.060um
paint via3
box 119.530um 219.590um 120.000um 220.060um
paint via3
box 119.055um 219.500um 119.525um 225.40um
paint met4
# ---- ui_in[6]: macro x=121.05  template x=122.05  track y=220.45
box 120.910um 216.60um 121.190um 221.100um
paint met2
box 120.250um 220.450um 121.850um 221.100um
paint met2
paint met3
box 120.340um 220.540um 120.810um 221.010um
paint via2
box 121.290um 220.540um 121.760um 221.010um
paint via2
box 120.250um 220.450um 122.850um 221.100um
paint met3
box 121.250um 220.450um 122.850um 221.100um
paint met3
paint met4
box 121.340um 220.540um 121.810um 221.010um
paint via3
box 122.290um 220.540um 122.760um 221.010um
paint via3
box 121.815um 220.450um 122.285um 225.40um
paint met4
# ---- ui_in[5]: macro x=124.27  template x=124.81  track y=221.4
box 124.130um 216.60um 124.410um 222.050um
paint met2
box 123.470um 221.400um 125.070um 222.050um
paint met2
paint met3
box 123.560um 221.490um 124.030um 221.960um
paint via2
box 124.510um 221.490um 124.980um 221.960um
paint via2
box 123.470um 221.400um 125.610um 222.050um
paint met3
box 124.010um 221.400um 125.610um 222.050um
paint met3
paint met4
box 124.100um 221.490um 124.570um 221.960um
paint via3
box 125.050um 221.490um 125.520um 221.960um
paint via3
box 124.575um 221.400um 125.045um 225.40um
paint met4
# ---- ui_in[4]: macro x=127.49  template x=127.57  track y=222.35
box 127.350um 216.60um 127.630um 223.000um
paint met2
box 126.690um 222.350um 128.290um 223.000um
paint met2
paint met3
box 126.780um 222.440um 127.250um 222.910um
paint via2
box 127.730um 222.440um 128.200um 222.910um
paint via2
box 126.690um 222.350um 128.370um 223.000um
paint met3
box 126.770um 222.350um 128.370um 223.000um
paint met3
paint met4
box 126.860um 222.440um 127.330um 222.910um
paint via3
box 127.810um 222.440um 128.280um 222.910um
paint via3
box 127.335um 222.350um 127.805um 225.40um
paint met4
# ---- ui_in[3]: macro x=130.71  template x=130.33  track y=217.6
box 130.570um 216.60um 130.850um 218.250um
paint met2
box 129.910um 217.600um 131.510um 218.250um
paint met2
paint met3
box 130.000um 217.690um 130.470um 218.160um
paint via2
box 130.950um 217.690um 131.420um 218.160um
paint via2
box 129.530um 217.600um 131.510um 218.250um
paint met3
box 129.530um 217.600um 131.130um 218.250um
paint met3
paint met4
box 129.620um 217.690um 130.090um 218.160um
paint via3
box 130.570um 217.690um 131.040um 218.160um
paint via3
box 130.095um 217.600um 130.565um 225.40um
paint met4
# ---- ui_in[2]: macro x=133.93  template x=133.09  track y=218.55
box 133.790um 216.60um 134.070um 219.200um
paint met2
box 133.130um 218.550um 134.730um 219.200um
paint met2
paint met3
box 133.220um 218.640um 133.690um 219.110um
paint via2
box 134.170um 218.640um 134.640um 219.110um
paint via2
box 132.290um 218.550um 134.730um 219.200um
paint met3
box 132.290um 218.550um 133.890um 219.200um
paint met3
paint met4
box 132.380um 218.640um 132.850um 219.110um
paint via3
box 133.330um 218.640um 133.800um 219.110um
paint via3
box 132.855um 218.550um 133.325um 225.40um
paint met4
# ---- ui_in[1]: macro x=137.15  template x=135.85  track y=219.5
box 137.010um 216.60um 137.290um 220.150um
paint met2
box 136.350um 219.500um 137.950um 220.150um
paint met2
paint met3
box 136.440um 219.590um 136.910um 220.060um
paint via2
box 137.390um 219.590um 137.860um 220.060um
paint via2
box 135.050um 219.500um 137.950um 220.150um
paint met3
box 135.050um 219.500um 136.650um 220.150um
paint met3
paint met4
box 135.140um 219.590um 135.610um 220.060um
paint via3
box 136.090um 219.590um 136.560um 220.060um
paint via3
box 135.615um 219.500um 136.085um 225.40um
paint met4
# ---- ui_in[0]: macro x=140.37  template x=138.61  track y=220.45
box 140.230um 216.60um 140.510um 221.100um
paint met2
box 139.570um 220.450um 141.170um 221.100um
paint met2
paint met3
box 139.660um 220.540um 140.130um 221.010um
paint via2
box 140.610um 220.540um 141.080um 221.010um
paint via2
box 137.810um 220.450um 141.170um 221.100um
paint met3
box 137.810um 220.450um 139.410um 221.100um
paint met3
paint met4
box 137.900um 220.540um 138.370um 221.010um
paint via3
box 138.850um 220.540um 139.320um 221.010um
paint via3
box 138.375um 220.450um 138.845um 225.40um
paint met4
# ---- rst_n: macro x=143.59  template x=141.37  track y=221.4
box 143.450um 216.60um 143.730um 222.050um
paint met2
box 142.790um 221.400um 144.390um 222.050um
paint met2
paint met3
box 142.880um 221.490um 143.350um 221.960um
paint via2
box 143.830um 221.490um 144.300um 221.960um
paint via2
box 140.570um 221.400um 144.390um 222.050um
paint met3
box 140.570um 221.400um 142.170um 222.050um
paint met3
paint met4
box 140.660um 221.490um 141.130um 221.960um
paint via3
box 141.610um 221.490um 142.080um 221.960um
paint via3
box 141.135um 221.400um 141.605um 225.40um
paint met4
# ---- clk: macro x=146.81  template x=144.13  track y=222.35
box 146.670um 216.60um 146.950um 223.000um
paint met2
box 146.010um 222.350um 147.610um 223.000um
paint met2
paint met3
box 146.100um 222.440um 146.570um 222.910um
paint via2
box 147.050um 222.440um 147.520um 222.910um
paint via2
box 143.330um 222.350um 147.610um 223.000um
paint met3
box 143.330um 222.350um 144.930um 223.000um
paint met3
paint met4
box 143.420um 222.440um 143.890um 222.910um
paint via3
box 144.370um 222.440um 144.840um 222.910um
paint via3
box 143.895um 222.350um 144.365um 225.40um
paint met4
# ---- ena: macro x=150.03  template x=146.89  track y=217.6
box 149.890um 216.60um 150.170um 218.250um
paint met2
box 149.230um 217.600um 150.830um 218.250um
paint met2
paint met3
box 149.320um 217.690um 149.790um 218.160um
paint via2
box 150.270um 217.690um 150.740um 218.160um
paint via2
box 146.090um 217.600um 150.830um 218.250um
paint met3
box 146.090um 217.600um 147.690um 218.250um
paint met3
paint met4
box 146.180um 217.690um 146.650um 218.160um
paint via3
box 147.130um 217.690um 147.600um 218.160um
paint via3
box 146.655um 217.600um 147.125um 225.40um
paint met4
save