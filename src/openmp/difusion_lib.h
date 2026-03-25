#ifndef DIFUSION_LIB_H
#define DIFUSION_LIB_H

#include <math.h>
#include <omp.h>
#include <stdio.h>
#include <stdlib.h>

#define D 4.0
#define TCOOL 300.0
#define THOT 700.0

typedef struct {
    double w;
    double h;
    double dx;
    double dy;
    int nx;
    int ny;
    double dx2;
    double dy2;
    double dt;
} SimParams;

typedef struct {
    double **data;
    int rows;
    int cols;
} Matrix;

SimParams *create_sim_params(double w, double h, double dx, double dy);
void free_sim_params(SimParams *params);

Matrix *create_matrix(int rows, int cols);
void free_matrix(Matrix *mat);

void initialize_conditions(Matrix *mat, SimParams *params);
void time_step(Matrix *u0, Matrix *u, SimParams *params);
void copy_matrix(Matrix *src, Matrix *dest);

void save_csv(Matrix *mat, int step, const char *prefix);
int is_in_list(int *list, int length, int value);

#endif