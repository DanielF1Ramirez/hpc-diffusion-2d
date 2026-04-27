#include "difusion_lib.h"

SimParams *create_sim_params(double w, double h, double dx, double dy) {
    if (w <= 0 || h <= 0 || dx <= 0 || dy <= 0) {
        return NULL;
    }

    SimParams *params = (SimParams *)malloc(sizeof(SimParams));
    if (!params) {
        return NULL;
    }

    params->w = w;
    params->h = h;
    params->dx = dx;
    params->dy = dy;
    params->nx = (int)(w / dx);
    params->ny = (int)(h / dy);

    if (params->nx <= 0 || params->ny <= 0) {
        free(params);
        return NULL;
    }

    params->dx2 = dx * dx;
    params->dy2 = dy * dy;
    params->dt = params->dx2 * params->dy2 / (2.0 * D * (params->dx2 + params->dy2));
    return params;
}

void free_sim_params(SimParams *params) {
    free(params);
}

Matrix *create_matrix(int rows, int cols) {
    if (rows <= 0 || cols <= 0) {
        return NULL;
    }

    Matrix *mat = (Matrix *)malloc(sizeof(Matrix));
    if (!mat) {
        return NULL;
    }

    mat->rows = rows;
    mat->cols = cols;

    double *data_block = (double *)malloc(rows * cols * sizeof(double));
    mat->data = (double **)malloc(rows * sizeof(double *));

    if (!data_block || !mat->data) {
        free(data_block);
        free(mat->data);
        free(mat);
        return NULL;
    }

    for (int i = 0; i < rows; i++) {
        mat->data[i] = &data_block[i * cols];
    }

    return mat;
}

void free_matrix(Matrix *mat) {
    if (!mat) {
        return;
    }

    if (mat->data) {
        free(mat->data[0]);
    }
    free(mat->data);
    free(mat);
}

void initialize_conditions(Matrix *mat, SimParams *params) {
    double r = 2.0;
    double cx = params->w / 2.0;
    double cy = params->h / 2.0;
    double r2 = r * r;

    #pragma omp parallel for collapse(2)
    for (int i = 0; i < mat->rows; ++i) {
        for (int j = 0; j < mat->cols; ++j) {
            double x = i * params->dx;
            double y = j * params->dy;
            double p2 = (x - cx) * (x - cx) + (y - cy) * (y - cy);
            mat->data[i][j] = (p2 < r2) ? THOT : TCOOL;
        }
    }
}

void time_step(Matrix *u0, Matrix *u, SimParams *params) {
    #pragma omp parallel for collapse(2)
    for (int i = 1; i < u->rows - 1; ++i) {
        for (int j = 1; j < u->cols - 1; ++j) {
            u->data[i][j] = u0->data[i][j] + D * params->dt *
                                               ((u0->data[i + 1][j] - 2 * u0->data[i][j] + u0->data[i - 1][j]) / params->dx2 +
                                                (u0->data[i][j + 1] - 2 * u0->data[i][j] + u0->data[i][j - 1]) / params->dy2);
        }
    }
}

void copy_matrix(Matrix *src, Matrix *dest) {
    for (int i = 0; i < src->rows; ++i) {
        for (int j = 0; j < src->cols; ++j) {
            dest->data[i][j] = src->data[i][j];
        }
    }
}

void save_csv(Matrix *mat, int step, const char *prefix) {
    char filename[128];
    snprintf(filename, sizeof(filename), "%s_step_%04d.csv", prefix, step);

    FILE *file = fopen(filename, "w");
    if (!file) {
        perror("Error opening output file");
        return;
    }

    for (int i = 0; i < mat->rows; ++i) {
        for (int j = 0; j < mat->cols; ++j) {
            fprintf(file, "%.6f", mat->data[i][j]);
            if (j < mat->cols - 1) {
                fprintf(file, ",");
            }
        }
        fprintf(file, "\n");
    }

    fclose(file);
}

int is_in_list(int *list, int length, int value) {
    for (int i = 0; i < length; i++) {
        if (list[i] == value) {
            return 1;
        }
    }
    return 0;
}
