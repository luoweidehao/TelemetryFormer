import torch
print(torch.cuda.is_available())  # True表示GPU可用
print(torch.cuda.device_count())    # GPU数量