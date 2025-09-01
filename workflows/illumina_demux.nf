// Modules
include { INPUT_CHECK }                 from './../modules/input_check'
include { BCL2FASTQ }                   from './../modules/bcl2fastq'
include { INTEROP_SUMMARY }             from './../modules/interop/summary'
include { MULTIQC }                     from './../modules/multiqc/main'
include { CUSTOM_DUMPSOFTWAREVERSIONS } from './../modules/custom/dumpsoftwareversions'


workflow ILLUMINA_DEMUX {

    main:

    ch_input          = params.input ? Channel.fromPath(params.input, checkIfExists: true) : Channel.value([])
    ch_multiqc_config = params.multiqc_config   ? Channel.fromPath(params.multiqc_config, checkIfExists: true).collect() : Channel.value([])
    ch_multiqc_logo   = params.multiqc_logo     ? Channel.fromPath(params.multiqc_logo, checkIfExists: true).collect() : Channel.value([])

    ch_versions = Channel.from([])
    multiqc_files = Channel.from([])

    samplesheet = params.samplesheet ? Channel.fromPath(params.samplesheet, checkIfExists: true) : Channel.fromPath("${params.input}/SampleSheet.csv", checkIfExists: true)

    // we need a meta hash with at minimum a sample_id
    def sample_id = file(params.input).getBaseName()

    /*
    Check if the samplesheet format is valid;
    this is a dummy function for now until proper
    validation has been coded
    */
    INPUT_CHECK(samplesheet)

    /*
    bcl2fastq expects the samplesheet as part of the input channel
    [ meta, run_dir, samplesheet ]
    */
    ch_input.map { i ->
        def meta = [:]
        meta.sample_id = sample_id
        tuple(meta, i)
    }.join(
        INPUT_CHECK.out.csv.map { c ->
            def meta = [:]
            meta.sample_id = sample_id
            tuple(meta,c)
        },
        remainder:true
    ).set { ch_input_with_csv }

    BCL2FASTQ(
        ch_input_with_csv
    )
    ch_versions = ch_versions.mix(BCL2FASTQ.out.versions)
    multiqc_files = multiqc_files.mix(BCL2FASTQ.out.stats.map {m,s -> s})

    INTEROP_SUMMARY(
        BCL2FASTQ.out.dir
    )
    ch_versions = ch_versions.mix(INTEROP_SUMMARY.out.versions)
    multiqc_files = multiqc_files.mix(INTEROP_SUMMARY.out.csv.map {m,c -> c})

    CUSTOM_DUMPSOFTWAREVERSIONS(
        ch_versions.unique().collectFile(name: 'collated_versions.yml')
    )

    multiqc_files = multiqc_files.mix(CUSTOM_DUMPSOFTWAREVERSIONS.out.mqc_yml)

    MULTIQC(
        multiqc_files.collect(),
        ch_multiqc_config,
        ch_multiqc_logo
    )

    emit:
    qc = MULTIQC.out.html
}
