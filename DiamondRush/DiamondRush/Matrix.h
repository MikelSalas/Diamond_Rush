#pragma once

#include <stdexcept>
#include <iostream>
#include <vector>

using std::vector;
using std::runtime_error;

template <typename E>
class Matrix {
private:
	int rows;
	int columns;
	vector<E> matrix; //se utiliza vectores para ser un espacio continuo en memoria

	int index(int r, int c) const {
		if (r < 0 || r >= rows) {
			throw runtime_error("Out of bounds(row)");
		}
		if (c < 0 || c >= columns) {
			throw runtime_error("Out of bounds(columns)");
		}
		return r * columns + c;
	}

public:
	int currentRow = 0;
	int currentCol = 0;
	Matrix(int rows, int columns) : rows(rows), columns(columns), matrix(rows*columns) {
		if (rows <= 0 || columns <= 0)
			throw runtime_error("Rows and Columns must be greater than zero");
	}

	E* data() {
		return matrix.data();
	}

	const E* data() const {
		return matrix.data();
	} 

	E getValue(int row, int column) const {
		return matrix[index(row, column)];
	}

	void setValue(int row, int column, E value) {
		matrix[index(row, column)] = value;
	}
	int getRows() {
		return rows;
	}
	int getColumns() {
		return columns;
	}
	void setAll(E value) {
		std::fill(matrix.begin(), matrix.end(), value);
	}

	void setCurrent(int x, int y) {
		currentRow = x;
		currentCol = y;
	}
	E getCurrent() const {
		return getValue(currentRow, currentCol);
	}
};

