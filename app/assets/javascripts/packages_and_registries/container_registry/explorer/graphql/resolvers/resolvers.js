import axios from '~/lib/utils/axios_utils';

export default {
  Query: {
    continuousContainerScanning(_, { securityConfigurationPath }) {
      return axios.get(securityConfigurationPath).then(({ data }) => {
        return {
          isEnabled: data.continuous_vulnerability_scans_enable,
        };
      });
    },
  },
};
