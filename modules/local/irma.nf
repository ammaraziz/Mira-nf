process IRMA {
    tag "${sample}"

    label 'process_high'
    container 'cdcgov/irma:v1.3.5'

    input:
    tuple val(sample), path(subsampled_fastq_files), path(irma_custom), val(module)

    output:
    tuple val(sample), path("${sample}/"), emit: directory
    tuple val(sample), path("${sample}/amended_consensus/"), emit: amended_consensus, optional: true
    tuple val(sample), path("${sample}/figures/"), emit: figures, optional: true
    tuple val(sample), path("${sample}/intermediate/"), emit: intermediate, optional: true
    tuple val(sample), path("${sample}/logs/"), emit: logs, optional: true
    tuple val(sample), path("${sample}/matrices/"), emit: matrices, optional: true
    tuple val(sample), path("${sample}/secondary/"), emit: secondary, optional: true
    tuple val(sample), path("${sample}/tables/"), emit: tables, optional: true
    tuple val(sample), path("${sample}/residual_assembly/"), emit: residual_assembly, optional: true
    tuple val(sample), path("${sample}/secondary_assembly/"), emit: secondary_assembly, optional: true
    tuple val(sample), path("${sample}/*.a2m"), emit: a2m, optional: true
    tuple val(sample), path("${sample}/*.pad.fa"), emit: pad_fa, optional: true
    tuple val(sample), path("${sample}/*.pad.txt"), emit: pad_txt, optional: true
    path 'versions.yml', emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''

    """
    IRMA \\
        ${module} \\
        ${subsampled_fastq_files} \\
        ${sample} \\
        --external-config ${irma_custom} \\
        2> ${sample}.irma.stderr.log | tee -a ${sample}.irma.stdout.log

    ## Moving IRMA outputs to top directory to remove nested directory situation in Mira-nf output
    mkdir -p ./IRMA
    mv ${sample}/* *.log ./IRMA/
    mv ./IRMA ./${sample}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}": irma: \$(echo \$(IRMA | grep -o "v[0-9][^ ]*" | cut -c 2-))
    END_VERSIONS
    """

    stub:
    def args = task.ext.args ?: ''

    """

    cat <<-END_VERSIONS > versions.yml
    "${task.process}": irma: \$(echo \$(IRMA | grep -o "v[0-9][^ ]*" | cut -c 2-))
    END_VERSIONS
    """
}
