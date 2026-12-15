import mockShareTest from './MockShare.test';
import localUnitTest from './LocalUnit.test';

export default function testsuite() {
  localUnitTest();
  mockShareTest();
}
