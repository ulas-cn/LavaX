-- Purpose: Increase group_concat_max_len to avoid truncated column lists.
SET SESSION group_concat_max_len = 100000;
