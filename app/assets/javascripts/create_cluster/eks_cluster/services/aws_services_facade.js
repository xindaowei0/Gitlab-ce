/* global AWS */
export const fetchRegions = () =>
  new Promise((resolve, reject) => {
    const ec2 = new AWS.EC2();

    ec2
      .describeRegions()
      .on('success', ({ data: { Regions: regions } }) => {
        const transformedRegions = regions.map(({ RegionName: name }) => ({ name }));

        resolve(transformedRegions);
      })
      .on('error', error => {
        reject(error);
      })
      .send();
  });

export default () => {};
