// Mapping of subtotal to respective dimensions and weight
Map<double, Map<String, dynamic>> subtotalMapping = {
  2499: {"length": 20, "breadth": 12, "height": 10, "weight": 0.6},
  1499: {"length": 18, "breadth": 12, "height": 10, "weight": 0.3},
  2998: {"length": 20, "breadth": 12, "height": 10, "weight": 0.6},
  2498: {"length": 25, "breadth": 15, "height": 12, "weight": 0.9},
  3497: {"length": 25, "breadth": 15, "height": 15, "weight": 1.2},
  3997:{"length": 22, "breadth": 20, "height": 15, "weight": 1.3},
  1799:{"length": 24, "breadth": 14, "height": 7, "weight": 0.456},
  // 2498: {"length": 24, "breadth": 20, "height": 12, "weight": 0.9},
};

// Map<double, List<Map<String, dynamic>>> subtotalMapping = {
//   2499: [
//     {"length": 20, "breadth": 12, "height": 10, "weight": 0.6}
//   ],
//   1499: [
//     {"length": 18, "breadth": 12, "height": 10, "weight": 0.3}
//   ],
//   2998: [
//     {"length": 20, "breadth": 12, "height": 10, "weight": 0.6}
//   ],
//   2498: [
//     {"length": 25, "breadth": 15, "height": 12, "weight": 0.9},
//     {"length": 24, "breadth": 20, "height": 12, "weight": 0.95},
//   ],
//   3497: [
//     {"length": 25, "breadth": 15, "height": 15, "weight": 1.2}
//   ],
//   3997: [
//     {"length": 22, "breadth": 20, "height": 15, "weight": 1.3}
//   ],
//   1799: [
//     {"length": 24, "breadth": 14, "height": 7, "weight": 0.456}
//   ],
// };