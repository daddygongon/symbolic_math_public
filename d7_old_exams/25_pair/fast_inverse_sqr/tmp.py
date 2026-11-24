import numpy as np


def invsqrt(x):
    # y = 1/sqrt(x) = 2 ^ (-1/2 * log2(x))
    x = np.array(x, dtype=np.float32)
    X = x.view(np.int32)
    Y = np.int32(0x5F3759DF) - (X >> 1)
    y = Y.view(np.float32)

    # Newton's method
    threehalfs = 1.5
    x2 = x * 0.5
    y = y * (threehalfs - (x2 * y * y))  # 1st iteration
    # y = y * (threehalfs - (x2 * y * y))  # 2nd iteration (optional)

    return y


if __name__ == "__main__":
    ave_error = 0
    max_error = 0

    xs = np.arange(1, 101, dtype=np.float32)
    ys = 1 / np.sqrt(xs)
    fys = invsqrt(xs)

    for x, y, fy in zip(xs, ys, fys):
        print(f"{x}, {y}, {fy}")
        error = abs((fy - y) / y) * 100
        ave_error += error
        if error > max_error:
            max_error = error

    ave_error /= len(xs)
    print(f"ave_error = {ave_error}, max_error = {max_error}")
