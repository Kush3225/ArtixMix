import numpy as np
import matplotlib.pyplot as plt

dry = np.array([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.4375, 0.375, 0.3125, 0.25, 0.1875, 0.125, 0.0625, 0])
wet = dry[: : -1]

sum = dry + wet

plt.plot(dry, label = "dry")
plt.plot(wet, label = "wet")
plt.legend()
plt.show()

