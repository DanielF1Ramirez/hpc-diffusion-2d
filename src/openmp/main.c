#include "difusion_lib.h"
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    printf("--- 2D Diffusion Simulation (OpenMP) ---\n");

    double w;
    double h;
    double dx;
    double dy;

    printf("Enter plate width (w): ");
    if (scanf("%lf", &w) != 1 || w <= 0) {
        fprintf(stderr, "Error: invalid input for w\n");
        return EXIT_FAILURE;
    }

    printf("Enter plate height (h): ");
    if (scanf("%lf", &h) != 1 || h <= 0) {
        fprintf(stderr, "Error: invalid input for h\n");
        return EXIT_FAILURE;
    }

    printf("Enter x step (dx): ");
    if (scanf("%lf", &dx) != 1 || dx <= 0) {
        fprintf(stderr, "Error: invalid input for dx\n");
        return EXIT_FAILURE;
    }

    printf("Enter y step (dy): ");
    if (scanf("%lf", &dy) != 1 || dy <= 0) {
        fprintf(stderr, "Error: invalid input for dy\n");
        return EXIT_FAILURE;
    }

    SimParams *params = create_sim_params(w, h, dx, dy);
    if (!params) {
        fprintf(stderr, "Error: failed to create valid simulation parameters\n");
        return EXIT_FAILURE;
    }

    printf("\nComputed parameters:\n");
    printf("Grid points in x (nx): %d\n", params->nx);
    printf("Grid points in y (ny): %d\n", params->ny);
    printf("Time step (dt): %.8f\n", params->dt);

    if (params->nx > 1000 || params->ny > 1000) {
        printf("\nWarning: very large grid (%d x %d).\n", params->nx, params->ny);
        printf("This may consume significant memory. Continue? (y/n): ");

        char answer;
        if (scanf(" %c", &answer) != 1) {
            fprintf(stderr, "Error reading response\n");
            free_sim_params(params);
            return EXIT_FAILURE;
        }

        if (answer != 'y' && answer != 'Y') {
            printf("Simulation canceled.\n");
            free_sim_params(params);
            return EXIT_SUCCESS;
        }
    }

    Matrix *u0 = create_matrix(params->nx, params->ny);
    Matrix *u = create_matrix(params->nx, params->ny);
    if (!u0 || !u) {
        fprintf(stderr, "Error: failed to allocate simulation matrices\n");
        free_matrix(u0);
        free_matrix(u);
        free_sim_params(params);
        return EXIT_FAILURE;
    }

    double start_time = omp_get_wtime();

    initialize_conditions(u0, params);

    int steps_to_save[] = {0, 10, 50, 100};
    int num_saves = sizeof(steps_to_save) / sizeof(steps_to_save[0]);
    int total_steps = 101;
    const char *output_prefix = "difusion_paralela";

    if (is_in_list(steps_to_save, num_saves, 0)) {
        printf("Saving initial state (step 0)...\n");
        save_csv(u0, 0, output_prefix);
    }

    copy_matrix(u0, u);

    for (int step = 1; step < total_steps; ++step) {
        time_step(u0, u, params);

        if (is_in_list(steps_to_save, num_saves, step)) {
            printf("Saving state at step %d...\n", step);
            save_csv(u, step, output_prefix);
        }

        copy_matrix(u, u0);
    }

    double end_time = omp_get_wtime();
    double elapsed_time = end_time - start_time;

    free_matrix(u0);
    free_matrix(u);
    free_sim_params(params);

    printf("\nSimulation completed.\n");
    printf("Data saved with prefix: %s\n", output_prefix);
    printf("Execution time: %.4f seconds\n", elapsed_time);

    return EXIT_SUCCESS;
}
