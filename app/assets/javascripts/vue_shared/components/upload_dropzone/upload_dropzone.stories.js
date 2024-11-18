import UploadDropzone from './upload_dropzone.vue';

export default {
  component: UploadDropzone,
  title: 'vue_shared/components/upload_dropzone/upload_dropzone',
};

const Template = (args, { argTypes }) => ({
  components: { UploadDropzone },

  props: Object.keys(argTypes),
  template: '<UploadDropzone v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  displayAsCard: false,
  enableDragBehavior: false,
  uploadSingleMessage: 'Drop or %{linkStart}upload%{linkEnd} file to attach',
  uploadMultipleMessage: 'Drop or %{linkStart}upload%{linkEnd} files to attach',
  dropToStartMessage: 'Drop your Private Key file to start the upload.',
  validFileMimetypes: ['.p8'],
  singleFileSelection: true,
  inputFieldName: 'service[dropzone_file_name]',
  shouldUpdateInputOnFileDrop: true,
};
