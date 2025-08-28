# 411m_1x_no_fsdp.json

Default config was:
- tokens is the total number of tokens in the shards = 409,800
- train_num_samples is originally tokens (409800) // num_checkpoints (default is 5) and is again divided (//) by the seq_len (2048)
- so train_num_samples = 409800 // 5 // 2048 = 40
- total_steps = train_num_samples // global_bs (512) = 0 

which causes training to not happen because tokens depends on dataset and seq_len is fixed.

Change:
- num_checkpoints = 2 (setting commandline arg --num_checkpoints )
- global_bs = 20

Which gives:
- train_num_samples = 409800 // 2 // 2048 = 100
- total_steps = train_num_samples // global_bs (20) = 5

if **multiple_data_passes** is to be used then tokens can be set to an integer number
multiple of the actual number of tokens in the dataset which is :
```maths
  2048 * SAMPLES IN SHARD * NUMBER OF SHARDS
```

```json
{
    "model": "training/open_lm_configs/d=1024_l=24_h=8.json",
    "params": 411616256,
    "params_no_embed": 359973888,
    "tokens": 409800,
    "warmup": 2000,
    "lr": 0.003,
    "wd": 0.033,
    "cd": 3e-05,
    "global_bs": 20,
    "acc": 8,
    "qk_norm": true,
    "z_loss": 1e-4,
    "grad_checkpointing": false,
    "fsdp_flags": [],
    "chinchilla_multiplier": 1
}
```