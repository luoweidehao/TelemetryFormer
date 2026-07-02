import argparse

parser = argparse.ArgumentParser(description='Time-Series Anomaly Detection')
parser.add_argument('--dataset', 
					metavar='-d', 
					type=str, 
					required=False,
					default='synthetic',
                    help="dataset from ['synthetic', 'SMD']")
parser.add_argument('--model', 
					metavar='-m', 
					type=str, 
					required=False,
					default='TelemetryFormer',
                    help="model name")
parser.add_argument('--test', 
					action='store_true', 
					help="test the model")
parser.add_argument('--no-cuda',
					action='store_true',
					help="disable CUDA even if a GPU is available")
parser.add_argument('--retrain', 
					action='store_true', 
					help="retrain the model")
parser.add_argument('--less', 
					action='store_true', 
					help="train using less data")
parser.add_argument('--no-plots',
					action='store_true',
					help="skip plot generation")
parser.add_argument('--epochs',
					type=int,
					default=5,
					help="number of training epochs")
parser.add_argument('--save-name',
					type=str,
					default='',
					help="custom result/checkpoint name; defaults to <model>_<dataset>")
parser.add_argument('--graph-threshold',
					type=float,
					default=0.5,
					help="absolute correlation threshold for sensor dependency edges")
parser.add_argument('--graph-topk',
					type=int,
					default=0,
					help="optional top-k correlated neighbours per sensor; 0 disables top-k filtering")
parser.add_argument('--graph-alpha',
					type=float,
					default=0.3,
					help="initial residual weight for sensor dependency mixing")
parser.add_argument('--save-graph',
					action='store_true',
					help="save the learned/static sensor dependency matrix")
args = parser.parse_args()