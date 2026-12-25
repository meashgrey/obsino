"""Bit-exact FNV-1a model, variants and statistical metrics.

The C implementation lives in ``algorithm/src/hash_functions.c``. Every
variant here operates on unsigned 64-bit integers with ``& MASK64``, mirroring
C's wraparound. ``verify_vectors`` checks the five known-answer vectors from
``algorithm/.classroom/02-hash-functions.md``.
"""

from __future__ import annotations

import math
import random

import numpy as np

MASK64 = (1 << 64) - 1
OFFSET_BASIS = 0xCBF29CE484222325
FNV_PRIME = 0x100000001B3

TEST_VECTORS = {
    b"": 0xCBF29CE484222325,
    b"a": 0xAF63DC4C8601EC8C,
    b"ab": 0x089C4407B545986A,
    b"abc": 0xE71FA2190541574B,
    b"hello": 0xA430D84680AABD0B,
}


# ---------------------------------------------------------------- hash variants
def fnv1a(data: bytes, seed: int = OFFSET_BASIS, prime: int = FNV_PRIME) -> int:
    state = seed & MASK64
    for byte in data:
        state ^= byte
        state = (state * prime) & MASK64
    return state


def fnv1(data: bytes, seed: int = OFFSET_BASIS, prime: int = FNV_PRIME) -> int:
    state = seed & MASK64
    for byte in data:
        state = (state * prime) & MASK64
        state ^= byte
    return state


def xor_only(data: bytes, seed: int = OFFSET_BASIS, prime: int = FNV_PRIME) -> int:
    state = seed & MASK64
    for byte in data:
        state ^= byte
    return state


def add_only(data: bytes, seed: int = OFFSET_BASIS, prime: int = FNV_PRIME) -> int:
    state = seed & MASK64
    for byte in data:
        state = (state + byte) & MASK64
    return state


def mul_add(data: bytes, seed: int = OFFSET_BASIS, prime: int = FNV_PRIME) -> int:
    state = seed & MASK64
    for byte in data:
        state = (state * prime + byte) & MASK64
    return state


def splitmix64_finalizer(value: int) -> int:
    z = (value + 0x9E3779B97F4A7C15) & MASK64
    z = ((z ^ (z >> 30)) * 0xBF58476D1CE4E5B9) & MASK64
    z = ((z ^ (z >> 27)) * 0x94D049BB133111EB) & MASK64
    return z ^ (z >> 31)


def fnv1a_finalized(
    data: bytes, seed: int = OFFSET_BASIS, prime: int = FNV_PRIME
) -> int:
    return splitmix64_finalizer(fnv1a(data, seed, prime))


def verify_vectors() -> None:
    for key, expected in TEST_VECTORS.items():
        got = fnv1a(key)
        if got != expected:
            raise AssertionError(f"fnv1a({key!r}) = {got:#x}, expected {expected:#x}")


# -------------------------------------------------------------------- general
def popcount(value: int) -> int:
    return int(value).bit_count()


def chi_square(counts: np.ndarray) -> tuple[float, float]:
    """Return (chi2, chi2/df) against a uniform bucket model."""
    counts = np.asarray(counts, dtype=float)
    expected = counts.sum() / len(counts)
    chi2 = float(((counts - expected) ** 2 / expected).sum())
    df = max(len(counts) - 1, 1)
    return chi2, chi2 / df


def bucket_counts(hashes, m: int, mode: str = "low") -> np.ndarray:
    counts = np.zeros(m, dtype=np.int64)
    for h in hashes:
        if mode == "low":
            b = h % m
        elif mode == "high":
            b = h >> (64 - int(math.log2(m)))
        elif mode == "prime":
            b = h % m
        else:
            raise ValueError(mode)
        counts[b] += 1
    return counts


def avalanche_matrix(
    fn,
    length: int = 8,
    samples: int = 96,
    seed: int = 20261216,
    **kwargs,
) -> np.ndarray:
    """P(output bit j flips | random input bit k is flipped).

    Returns an array of shape (64, length * 8) with rows = output bits and
    columns = input bit positions (byte 0 LSB first).
    """
    rng = random.Random(seed)
    messages = [rng.randbytes(length) for _ in range(samples)]
    matrix = np.zeros((64, length * 8), dtype=np.float64)
    for msg in messages:
        base = fn(msg, **kwargs)
        for bit in range(length * 8):
            flipped = bytearray(msg)
            flipped[bit // 8] ^= 1 << (bit % 8)
            diff = base ^ fn(bytes(flipped), **kwargs)
            if diff:
                # loop over set bits only
                d = diff
                while d:
                    low = d & -d
                    out_bit = low.bit_length() - 1
                    matrix[out_bit, bit] += 1.0
                    d ^= low
    matrix /= samples
    return matrix


def avalanche_summary(matrix: np.ndarray) -> dict:
    return {
        "overall": float(matrix.mean()),
        "output_bits": matrix.mean(axis=1),
        "input_bits": matrix.mean(axis=0),
        "low_output_byte": float(matrix[:8].mean()),
        "low_input_bit": float(matrix[:, 0].mean()),
    }


def leading_collision_rate(
    fn, seed: int, prime: int = FNV_PRIME, samples: int = 2000, seed_rng: int = 7
) -> float:
    """Fraction of messages m with fn(b'\\x00' + m) == fn(m)."""
    rng = random.Random(seed_rng)
    hits = 0
    for _ in range(samples):
        msg = rng.randbytes(8)
        if fn(b"\x00" + msg, seed, prime) == fn(msg, seed, prime):
            hits += 1
    return hits / samples


def eval_two_byte_domain(fn, **kwargs) -> np.ndarray:
    """Evaluate fn over all 65536 two-byte inputs, indexed by (b0 << 8) | b1."""
    out = np.empty(65536, dtype=np.uint64)
    for b0 in range(256):
        base = b0 << 8
        for b1 in range(256):
            out[base | b1] = fn(bytes((b0, b1)), **kwargs)
    return out


def fwht_boolean(truth: np.ndarray) -> np.ndarray:
    """Fast Walsh-Hadamard transform of a 0/1 truth table (numpy int64)."""
    a = np.asarray(truth, dtype=np.int64) * 2 - 1  # map {0,1} -> {-1,+1}
    h = 1
    n = len(a)
    while h < n:
        a = a.reshape(-1, 2 * h)
        x = a[:, :h].copy()
        y = a[:, h:].copy()
        a[:, :h] = x + y
        a[:, h:] = x - y
        a = a.reshape(-1)
        h *= 2
    return a


def mobius_transform(truth: np.ndarray) -> np.ndarray:
    """In-place ANF (Möbius) transform of a Boolean truth table over GF(2)."""
    f = np.array(truth, dtype=np.uint8).reshape(-1)
    n = len(f)
    h = 1
    while h < n:
        f = f.reshape(-1, 2 * h)
        f[:, h:] ^= f[:, :h]
        f = f.reshape(-1)
        h *= 2
    return f


def algebraic_degree(truth: np.ndarray, n_vars: int) -> int:
    anf = mobius_transform(truth)
    support = np.nonzero(anf)[0]
    if len(support) == 0:
        return 0
    return max(int(i).bit_count() for i in support)


def boolean_linearity_score(truth: np.ndarray) -> float:
    """max_{a,b} |E[(-1)^{f(x) + a.x + b}]|; 1 means affine, ~0 random."""
    spec = fwht_boolean(truth) / len(truth)
    return float(np.max(np.abs(spec)))
