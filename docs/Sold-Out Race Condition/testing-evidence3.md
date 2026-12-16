## Sold-Out Race Condition

### Objective

Verify that the system prevents orders when stock is insufficient.

### Procedure

1. Set menu stock to 1.
2. Submit the first order.
3. Submit the same order again.

### Result

- First order accepted successfully.
- Stock reduced to 0.
- Second order rejected with HTTP 409 Conflict.

### Status

✅ Verified